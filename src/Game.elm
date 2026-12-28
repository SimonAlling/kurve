module Game exposing
    ( ActiveGameState(..)
    , GameState(..)
    , LiveOrReplay(..)
    , PausedOrNot(..)
    , TickResult(..)
    , eventPrevention
    , firstUpdateTick
    , getCurrentRound
    , getFinishedRound
    , isReplay
    , modifyRoundState
    , prepareLiveRound
    , prepareReplayRound
    , prepareRoundFromKnownInitialState
    , reactToTick
    , recordUserInteraction
    , tickResultToGameState
    , togglePaused
    )

import Color exposing (Color)
import Config exposing (Config, WorldConfig)
import Dialog
import Dict exposing (Dict)
import Drawing exposing (WhatToDraw, getColorAndDrawingPosition)
import Events exposing (Prevention(..))
import Holes exposing (HoleStatus, Holiness(..), getHoliness, updateHoleStatus)
import Input exposing (Button)
import Math
import Overlay
import Players exposing (ParticipatingPlayers)
import Random
import Round exposing (FinishedRound(..), Kurves, Round, RoundInitialState, roundIsOver)
import Set exposing (Set)
import Spawn exposing (SpawnState, generateKurves)
import Thickness exposing (theThickness)
import Turning exposing (computeAngleChange, computeTurningState, turningStateFromHistory)
import Types.Angle as Angle exposing (Angle)
import Types.FrameTime exposing (LeftoverFrameTime)
import Types.Kurve as Kurve exposing (Fate(..), Kurve, UserInteraction(..), modifyReversedInteractions)
import Types.PlayerId exposing (PlayerId)
import Types.Score exposing (Score)
import Types.Speed as Speed
import Types.Tick as Tick exposing (Tick)
import Types.Tickrate as Tickrate
import Types.TurningState exposing (TurningState)
import World exposing (DrawingPosition, OccupiedPixels, Pixel, Position)


type GameState
    = Active (LiveOrReplay ()) PausedOrNot ActiveGameState
    | RoundOver (LiveOrReplay FinishedRound) PausedOrNot Tick Dialog.State


type PausedOrNot
    = Paused
    | NotPaused


type ActiveGameState
    = Spawning SpawnState Round
    | Moving LeftoverFrameTime Tick Round


type TickResult a
    = RoundKeepsGoing a
    | RoundEnds Tick FinishedRound


getCurrentRound : GameState -> Round
getCurrentRound gameState =
    case gameState of
        Active _ _ activeGameState ->
            getActiveRound activeGameState

        RoundOver liveOrReplay _ _ _ ->
            getFinishedRound liveOrReplay |> Round.unpackFinished


getActiveRound : ActiveGameState -> Round
getActiveRound activeGameState =
    case activeGameState of
        Spawning _ round ->
            round

        Moving _ _ round ->
            round


getFinishedRound : LiveOrReplay FinishedRound -> FinishedRound
getFinishedRound liveOrReplay =
    case liveOrReplay of
        Live finishedRound ->
            finishedRound

        Replay _ finishedRound ->
            finishedRound


modifyRoundState : (Round -> Round) -> GameState -> GameState
modifyRoundState f gameState =
    case gameState of
        Active liveOrReplay p (Moving leftoverFrameTime t roundState) ->
            Active liveOrReplay p <| Moving leftoverFrameTime t <| f roundState

        Active liveOrReplay p (Spawning s roundState) ->
            Active liveOrReplay p <| Spawning s <| f roundState

        _ ->
            gameState


type LiveOrReplay liveData
    = Live liveData
    | Replay Overlay.State FinishedRound


isReplay : GameState -> Bool
isReplay gameState =
    case gameState of
        Active liveOrReplay _ _ ->
            case liveOrReplay of
                Live _ ->
                    False

                Replay _ _ ->
                    True

        RoundOver liveOrReplay _ _ _ ->
            case liveOrReplay of
                Live _ ->
                    False

                Replay _ _ ->
                    True


firstUpdateTick : Tick
firstUpdateTick =
    -- Any buttons already pressed at round start are treated as having been pressed right before this tick.
    Tick.succ Tick.genesis


prepareLiveRound : Config -> Random.Seed -> ParticipatingPlayers (Maybe HoleStatus) -> Set String -> Round
prepareLiveRound config seed players pressedButtons =
    let
        recordInitialInteractions : List Kurve -> List Kurve
        recordInitialInteractions =
            List.map (recordUserInteraction pressedButtons firstUpdateTick)

        ( theKurves, seedAfterSpawn ) =
            Random.step (generateKurves config players) seed |> Tuple.mapFirst recordInitialInteractions
    in
    prepareRoundFromKnownInitialState config.world { seedAfterSpawn = seedAfterSpawn, spawnedKurves = theKurves }


prepareReplayRound : WorldConfig -> RoundInitialState -> Round
prepareReplayRound worldConfig initialState =
    prepareRoundFromKnownInitialState worldConfig initialState


prepareRoundFromKnownInitialState : WorldConfig -> RoundInitialState -> Round
prepareRoundFromKnownInitialState worldConfig initialState =
    let
        theKurves : List Kurve
        theKurves =
            initialState.spawnedKurves

        round : Round
        round =
            { kurves =
                { alive = theKurves
                , dead = []
                }
            , roundScores = Round.initScores theKurves
            , occupiedPixels = initialOccupiedPixels worldConfig theKurves
            , initialState = initialState
            }
    in
    round


initialOccupiedPixels : WorldConfig -> List Kurve -> OccupiedPixels
initialOccupiedPixels worldConfig =
    let
        placeKurve : Kurve -> OccupiedPixels -> OccupiedPixels
        placeKurve kurve =
            kurve.state.position
                |> World.drawingPosition
                |> World.occupyDrawingPosition
    in
    List.filter Kurve.isSolid >> List.foldl placeKurve (World.empty worldConfig)


reactToTick : Config -> Tick -> Round -> ( TickResult Round, WhatToDraw )
reactToTick config tick currentRound =
    let
        checkResult : ResultOfCheckingOneKurve
        -- Type name is slightly awkward; here it's the result of checking _all_ of them.
        checkResult =
            List.foldl
                (checkIndividualKurve config tick)
                { kurves =
                    { alive = [] -- We start with the empty list because the new one we'll create may not include all the Kurves from the old one.
                    , dead = currentRound.kurves.dead -- Dead Kurves, however, will not spring to life again.
                    }
                , roundScores = currentRound.roundScores
                , occupiedPixels = currentRound.occupiedPixels
                , coloredDrawingPositions = []
                }
                currentRound.kurves.alive

        newCurrentRound : Round
        newCurrentRound =
            { kurves = checkResult.kurves
            , roundScores = checkResult.roundScores
            , occupiedPixels = checkResult.occupiedPixels
            , initialState = currentRound.initialState
            }

        tickResult : TickResult Round
        tickResult =
            if roundIsOver checkResult.kurves then
                RoundEnds tick (Finished newCurrentRound)

            else
                RoundKeepsGoing newCurrentRound
    in
    ( tickResult
    , { headDrawing = checkResult.kurves.alive |> List.map getColorAndDrawingPosition
      , bodyDrawing = checkResult.coloredDrawingPositions
      }
    )


tickResultToGameState : LiveOrReplay () -> PausedOrNot -> TickResult ( LeftoverFrameTime, Tick, Round ) -> GameState
tickResultToGameState liveOrReplay pausedOrNot tickResult =
    case tickResult of
        RoundKeepsGoing ( leftoverFrameTime, tick, roundState ) ->
            Active liveOrReplay pausedOrNot (Moving leftoverFrameTime tick roundState)

        RoundEnds tickThatEndedIt finishedRound ->
            let
                liveOrReplayWithFinishedRound : LiveOrReplay FinishedRound
                liveOrReplayWithFinishedRound =
                    case liveOrReplay of
                        Live () ->
                            Live finishedRound

                        Replay overlayState originalFinishedRound ->
                            -- The freshly computed finished round should™ be equal to the original one that we already have, so we should be able to use either one.
                            -- I think it feels more natural to keep the one we already have.
                            Replay overlayState originalFinishedRound
            in
            RoundOver liveOrReplayWithFinishedRound pausedOrNot tickThatEndedIt Dialog.NotOpen


type alias ResultOfCheckingOneKurve =
    { kurves : Kurves
    , roundScores : Dict PlayerId Score
    , occupiedPixels : OccupiedPixels
    , coloredDrawingPositions : List ( Color, DrawingPosition )
    }


checkIndividualKurve :
    Config
    -> Tick
    -> Kurve
    -> ResultOfCheckingOneKurve
    -> ResultOfCheckingOneKurve
checkIndividualKurve config tick kurve { kurves, roundScores, occupiedPixels, coloredDrawingPositions } =
    let
        turningState : TurningState
        turningState =
            turningStateFromHistory tick kurve

        ( newKurveDrawingPositions, checkedKurve, fate ) =
            updateKurve config turningState occupiedPixels kurve

        occupiedPixelsAfterCheckingThisKurve : OccupiedPixels
        occupiedPixelsAfterCheckingThisKurve =
            List.foldl
                World.occupyDrawingPosition
                occupiedPixels
                newKurveDrawingPositions

        coloredDrawingPositionsAfterCheckingThisKurve : List ( Color, DrawingPosition )
        coloredDrawingPositionsAfterCheckingThisKurve =
            coloredDrawingPositions ++ List.map (Tuple.pair kurve.color) newKurveDrawingPositions

        ( kurvesAfterCheckingThisKurve, roundScoresAfterCheckingThisKurve ) =
            case fate of
                Dies ->
                    let
                        deadAfterCheckingThisKurve : List Kurve
                        deadAfterCheckingThisKurve =
                            checkedKurve :: kurves.dead
                    in
                    ( { kurves
                        | dead = deadAfterCheckingThisKurve
                      }
                    , Round.updateScores deadAfterCheckingThisKurve roundScores
                    )

                Lives ->
                    ( { kurves
                        | alive = kurves.alive ++ [ checkedKurve ]
                      }
                    , roundScores
                    )
    in
    { kurves = kurvesAfterCheckingThisKurve
    , roundScores = roundScoresAfterCheckingThisKurve
    , occupiedPixels = occupiedPixelsAfterCheckingThisKurve
    , coloredDrawingPositions = coloredDrawingPositionsAfterCheckingThisKurve
    }


type alias HolinessTransition =
    { oldHoliness : Holiness
    , newHoliness : Holiness
    }


evaluateMove : Config -> Position -> Position -> OccupiedPixels -> HolinessTransition -> ( List DrawingPosition, Fate )
evaluateMove config startingPoint desiredEndPoint occupiedPixels holinessTransition =
    let
        startingPointAsDrawingPosition : DrawingPosition
        startingPointAsDrawingPosition =
            World.drawingPosition startingPoint

        positionsToCheck : List DrawingPosition
        positionsToCheck =
            World.desiredDrawingPositions startingPoint desiredEndPoint

        checkPositions : List DrawingPosition -> DrawingPosition -> List DrawingPosition -> ( List DrawingPosition, Fate )
        checkPositions checked lastChecked remaining =
            case remaining of
                [] ->
                    ( checked, Lives )

                current :: rest ->
                    let
                        theHitbox : List Pixel
                        theHitbox =
                            World.hitbox lastChecked current

                        crashesIntoWall : Bool
                        crashesIntoWall =
                            List.member True
                                [ current.x < 0
                                , current.y < 0
                                , current.x > config.world.width - theThickness
                                , current.y > config.world.height - theThickness
                                ]

                        crashesIntoKurve : Bool
                        crashesIntoKurve =
                            List.any (World.isOccupied occupiedPixels) theHitbox

                        dies : Bool
                        dies =
                            crashesIntoWall || crashesIntoKurve
                    in
                    if dies then
                        ( checked, Dies )

                    else
                        checkPositions (current :: checked) current rest

        ( checkedPositionsReversed, evaluatedStatus ) =
            checkPositions [] startingPointAsDrawingPosition positionsToCheck

        { oldHoliness, newHoliness } =
            holinessTransition

        positionsToDraw : List DrawingPosition
        positionsToDraw =
            case ( evaluatedStatus, newHoliness ) of
                ( Lives, Holy ) ->
                    -- The Kurve lives and is holy. Nothing to draw.
                    []

                ( Lives, Solid ) ->
                    case oldHoliness of
                        Holy ->
                            -- The Kurve lives and just became solid. Draw everything it wanted to draw.
                            -- If the Kurve didn't visually move at all in this tick, then it should still be drawn.
                            -- There are at least two ways this can happen; see the PR/commit that added this comment.
                            if List.isEmpty checkedPositionsReversed then
                                List.singleton startingPointAsDrawingPosition

                            else
                                checkedPositionsReversed

                        Solid ->
                            -- The Kurve lives and is solid. Draw everything it wanted to draw.
                            checkedPositionsReversed

                ( Dies, Holy ) ->
                    case oldHoliness of
                        Holy ->
                            -- The Kurve died in the middle of a hole. Draw the last position it could be at.
                            -- If the Kurve couldn't move at all in this tick, then the last position where the Kurve could be before dying (and therefore the one to draw to represent the Kurve's death) is this tick's starting point.
                            -- Otherwise, the last position where the Kurve could be is the last checked position before death occurred.
                            List.singleton <| Maybe.withDefault startingPointAsDrawingPosition <| List.head checkedPositionsReversed

                        Solid ->
                            -- The Kurve died as it opened a hole. Draw the last position it could be at, but no need to default to the starting point because it must have been drawn in the previous tick.
                            List.take 1 checkedPositionsReversed

                ( Dies, Solid ) ->
                    case oldHoliness of
                        Holy ->
                            -- The Kurve died as it closed a hole. Draw all positions it could be at.
                            -- If the Kurve couldn't move at all in this tick, then the last position where the Kurve could be before dying (and therefore the one to draw to represent the Kurve's death) is this tick's starting point.
                            if List.isEmpty checkedPositionsReversed then
                                List.singleton startingPointAsDrawingPosition

                            else
                                checkedPositionsReversed

                        Solid ->
                            -- The Kurve died in the middle of a solid segment. Draw all positions it could be at.
                            checkedPositionsReversed
    in
    ( positionsToDraw |> List.reverse, evaluatedStatus )


updateKurve : Config -> TurningState -> OccupiedPixels -> Kurve -> ( List DrawingPosition, Kurve, Fate )
updateKurve config turningState occupiedPixels kurve =
    let
        distanceTraveledSinceLastTick : Float
        distanceTraveledSinceLastTick =
            Speed.toFloat config.kurves.speed / Tickrate.toFloat config.kurves.tickrate

        newDirection : Angle
        newDirection =
            Angle.map Math.fround <| Angle.add kurve.state.direction <| computeAngleChange config.kurves turningState

        ( x, y ) =
            kurve.state.position

        newPosition : Position
        newPosition =
            -- This is based on how the original MS-DOS game works:
            --
            --   * The coordinate system is "flipped" (wrt standard math) such that the Y axis points downwards.
            --   * Directions are zeroed around down, not right as in standard math.
            --   * User input is handled after moving, so the new direction doesn't affect this tick and is therefore NOT used here.
            --
            ( x + distanceTraveledSinceLastTick * Angle.sin kurve.state.direction |> Math.fround
            , y + distanceTraveledSinceLastTick * Angle.cos kurve.state.direction |> Math.fround
            )

        ( confirmedDrawingPositions, fate ) =
            evaluateMove
                config
                kurve.state.position
                newPosition
                occupiedPixels
                { oldHoliness = getHoliness kurve.state.holeStatus
                , newHoliness = getHoliness newHoleStatus
                }

        newHoleStatus : HoleStatus
        newHoleStatus =
            updateHoleStatus config.kurves kurve.state.holeStatus

        newKurveState : Kurve.State
        newKurveState =
            { position = newPosition
            , direction = newDirection
            , holeStatus = newHoleStatus
            }

        newKurve : Kurve
        newKurve =
            { kurve | state = newKurveState }
    in
    ( confirmedDrawingPositions
    , newKurve
    , fate
    )


recordUserInteraction : Set String -> Tick -> Kurve -> Kurve
recordUserInteraction pressedButtons nextTick kurve =
    let
        newTurningState : TurningState
        newTurningState =
            computeTurningState pressedButtons kurve
    in
    modifyReversedInteractions ((::) (HappenedBefore nextTick newTurningState)) kurve


eventPrevention : List Button -> GameState -> Events.Prevention
eventPrevention playerButtons gameState =
    case gameState of
        Active liveOrReplay _ _ ->
            case liveOrReplay of
                Live _ ->
                    -- The goal is to prevent as many inadvertent disruptions as possible while playing. Examples:
                    -- * Accidentally hitting F5
                    -- * Player inputs clashing with keyboard shortcuts (e.g. Alt to open the menu bar or Ctrl + 1 to switch to the first tab)
                    PreventDefault

                Replay _ _ ->
                    AllowDefaultExcept playerButtons

        RoundOver _ _ _ _ ->
            AllowDefaultExcept playerButtons


togglePaused : PausedOrNot -> PausedOrNot
togglePaused pausedOrNot =
    case pausedOrNot of
        Paused ->
            NotPaused

        NotPaused ->
            Paused
