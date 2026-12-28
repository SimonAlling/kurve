port module FroundBenchmark exposing (main)

{-| Plays out the same crash-free round over and over again, using the real `Game.reactToTick`.

Input (flags) and output (port) are used by measure.mjs.

-}

import Color exposing (Color)
import Colors
import Config exposing (Config)
import Game exposing (TickResult(..), prepareRoundFromKnownInitialState, reactToTick)
import Holes exposing (HoleStatus(..))
import Round exposing (Round)
import TestScenarioHelpers exposing (CumulativeInteraction, andProgramIt, makeZombieKurve, playerIds, roundWith)
import Types.Angle exposing (Angle(..))
import Types.Kurve exposing (Kurve)
import Types.PlayerId exposing (PlayerId)
import Types.Tick as Tick exposing (Tick)
import Types.TurningState exposing (TurningState(..))


port outputPort : Output -> Cmd msg


type alias Flags =
    { rounds : Int
    }


type alias Output =
    { roundsPlayed : Int
    , ticksPerRound : Int
    , kurvesAlive : Int
    , finalPositions : List ( Float, Float ) -- Lets the caller verify that it's really comparing different variants.
    }


main : Program Flags () Never
main =
    Platform.worker
        { init = \{ rounds } -> ( (), playRounds rounds |> outputPort )
        , update = never
        , subscriptions = always Sub.none
        }


config : Config
config =
    Config.default


ticksPerRound : Int
ticksPerRound =
    480


playRounds : Int -> Output
playRounds rounds =
    let
        recurse : Output -> Output
        recurse output =
            if output.roundsPlayed >= rounds then
                output

            else
                recurse
                    (prepareRoundFromKnownInitialState config.world (roundWith spawnedKurves)
                        |> playTicks Tick.genesis
                        |> toOutput (output.roundsPlayed + 1)
                    )
    in
    recurse { roundsPlayed = 0, ticksPerRound = 0, kurvesAlive = 0, finalPositions = [] }


playTicks : Tick -> Round -> ( Tick, Round )
playTicks lastTick round =
    if Tick.toInt lastTick >= ticksPerRound then
        ( lastTick, round )

    else
        let
            tick : Tick
            tick =
                Tick.succ lastTick
        in
        case reactToTick config tick round |> Tuple.first of
            RoundKeepsGoing nextRound ->
                playTicks tick nextRound

            RoundEnds _ (Round.Finished finalRound) ->
                ( tick, finalRound )


toOutput : Int -> ( Tick, Round ) -> Output
toOutput roundsPlayed ( lastTick, round ) =
    { roundsPlayed = roundsPlayed
    , ticksPerRound = Tick.toInt lastTick
    , kurvesAlive = List.length round.kurves.alive
    , finalPositions = List.map (.state >> .position) round.kurves.alive
    }


{-| Six Kurves, each wiggling its way from left to right in its own lane.

They must not crash, because then the amount of work could depend on tiny differences in their positions.

-}
spawnedKurves : List Kurve
spawnedKurves =
    [ makeKurve playerIds.red Colors.red
    , makeKurve playerIds.yellow Colors.yellow
    , makeKurve playerIds.orange Colors.orange
    , makeKurve playerIds.green Colors.green
    , makeKurve playerIds.pink Colors.pink
    , makeKurve playerIds.blue Colors.blue
    ]


makeKurve : PlayerId -> Color -> Kurve
makeKurve id color =
    makeZombieKurve
        { color = color
        , id = id
        , state =
            { position = ( 20, toFloat (40 + 80 * id) )
            , direction = Angle (pi / 2)
            , holeStatus = NoHoles
            }
        }
        |> andProgramIt wiggle


wiggle : List CumulativeInteraction
wiggle =
    ( 1, TurningRight )
        :: ( 10, TurningLeft )
        :: (List.repeat (ticksPerRound // 40) [ ( 20, TurningRight ), ( 20, TurningLeft ) ] |> List.concat)
