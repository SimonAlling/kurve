module FirstRoundTest exposing (theTest)

import Colors
import Effect exposing (Effect(..))
import Expect
import Input exposing (Button(..))
import List exposing (repeat)
import Main exposing (Model, Msg(..), init)
import Test
import TestHelpers exposing (getNumberOfSpawnTicks)
import TestHelpers.EndToEnd exposing (endToEndTest)
import TestHelpers.PlayerInput exposing (pressAndRelease)
import Types.FrameTime exposing (FrameTime)


theTest : Test.Test
theTest =
    let
        ( _, actualEffects ) =
            endToEndTest initialModel (messages (getNumberOfSpawnTicks initialModel.config.spawn))
    in
    Test.test "How the first round starts" <|
        \_ ->
            actualEffects
                |> Expect.equalLists expectedEffects


initialModel : Model
initialModel =
    init { initialSeedValue = 1337, settingsJsonFromLocalStorage = Nothing } |> Tuple.first


messages : Int -> List Msg
messages numberOfSpawnTicks =
    List.concat
        [ -- User proceeds to lobby:
          pressAndRelease (Key "Space")

        -- Green joins:
        , pressAndRelease (Key "ArrowLeft")

        -- Game is started:
        , pressAndRelease (Key "Space")

        -- Kurve spawns:
        , repeat numberOfSpawnTicks SpawnTick

        -- Kurve moves for a while, preferably until it has created at least one hole:
        , repeat 240 (AnimationFrame frameDeltaInMs)
        ]


{-| This isn't necessarily the only acceptable way for the first round to start, but with the effects exhaustively listed like this, every single change in observable behavior will be explicit in the diff.
-}
expectedEffects : List Effect
expectedEffects =
    [ DoNothing
    , DoNothing
    , DoNothing
    , DoNothing
    , ClearEverything
    , DoNothing

    -- Spawning:
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = []
        }

    -- Draw spawn position permanently:
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        , headDrawing = []
        }

    -- Start moving:
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 328, y = 296 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 329, y = 297 } ) ]
        , headDrawing = [ ( Colors.green, { x = 329, y = 297 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 330, y = 297 } ) ]
        , headDrawing = [ ( Colors.green, { x = 330, y = 297 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 331, y = 298 } ) ]
        , headDrawing = [ ( Colors.green, { x = 331, y = 298 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 332, y = 298 } ) ]
        , headDrawing = [ ( Colors.green, { x = 332, y = 298 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 333, y = 299 } ) ]
        , headDrawing = [ ( Colors.green, { x = 333, y = 299 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 334, y = 299 } ) ]
        , headDrawing = [ ( Colors.green, { x = 334, y = 299 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 334, y = 300 } ) ]
        , headDrawing = [ ( Colors.green, { x = 334, y = 300 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 335, y = 300 } ) ]
        , headDrawing = [ ( Colors.green, { x = 335, y = 300 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 336, y = 301 } ) ]
        , headDrawing = [ ( Colors.green, { x = 336, y = 301 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 337, y = 301 } ) ]
        , headDrawing = [ ( Colors.green, { x = 337, y = 301 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 338, y = 302 } ) ]
        , headDrawing = [ ( Colors.green, { x = 338, y = 302 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 339, y = 302 } ) ]
        , headDrawing = [ ( Colors.green, { x = 339, y = 302 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 340, y = 303 } ) ]
        , headDrawing = [ ( Colors.green, { x = 340, y = 303 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 340, y = 303 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 341, y = 304 } ) ]
        , headDrawing = [ ( Colors.green, { x = 341, y = 304 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 342, y = 304 } ) ]
        , headDrawing = [ ( Colors.green, { x = 342, y = 304 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 343, y = 305 } ) ]
        , headDrawing = [ ( Colors.green, { x = 343, y = 305 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 344, y = 305 } ) ]
        , headDrawing = [ ( Colors.green, { x = 344, y = 305 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 345, y = 306 } ) ]
        , headDrawing = [ ( Colors.green, { x = 345, y = 306 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 346, y = 306 } ) ]
        , headDrawing = [ ( Colors.green, { x = 346, y = 306 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 346, y = 307 } ) ]
        , headDrawing = [ ( Colors.green, { x = 346, y = 307 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 347, y = 307 } ) ]
        , headDrawing = [ ( Colors.green, { x = 347, y = 307 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 348, y = 308 } ) ]
        , headDrawing = [ ( Colors.green, { x = 348, y = 308 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 349, y = 308 } ) ]
        , headDrawing = [ ( Colors.green, { x = 349, y = 308 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 350, y = 309 } ) ]
        , headDrawing = [ ( Colors.green, { x = 350, y = 309 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 351, y = 309 } ) ]
        , headDrawing = [ ( Colors.green, { x = 351, y = 309 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 352, y = 310 } ) ]
        , headDrawing = [ ( Colors.green, { x = 352, y = 310 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 352, y = 310 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 353, y = 311 } ) ]
        , headDrawing = [ ( Colors.green, { x = 353, y = 311 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 354, y = 311 } ) ]
        , headDrawing = [ ( Colors.green, { x = 354, y = 311 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 355, y = 312 } ) ]
        , headDrawing = [ ( Colors.green, { x = 355, y = 312 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 356, y = 312 } ) ]
        , headDrawing = [ ( Colors.green, { x = 356, y = 312 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 357, y = 313 } ) ]
        , headDrawing = [ ( Colors.green, { x = 357, y = 313 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 358, y = 313 } ) ]
        , headDrawing = [ ( Colors.green, { x = 358, y = 313 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 358, y = 314 } ) ]
        , headDrawing = [ ( Colors.green, { x = 358, y = 314 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 359, y = 314 } ) ]
        , headDrawing = [ ( Colors.green, { x = 359, y = 314 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 360, y = 315 } ) ]
        , headDrawing = [ ( Colors.green, { x = 360, y = 315 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 361, y = 315 } ) ]
        , headDrawing = [ ( Colors.green, { x = 361, y = 315 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 362, y = 316 } ) ]
        , headDrawing = [ ( Colors.green, { x = 362, y = 316 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 363, y = 316 } ) ]
        , headDrawing = [ ( Colors.green, { x = 363, y = 316 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 364, y = 317 } ) ]
        , headDrawing = [ ( Colors.green, { x = 364, y = 317 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 364, y = 317 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 365, y = 318 } ) ]
        , headDrawing = [ ( Colors.green, { x = 365, y = 318 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 366, y = 318 } ) ]
        , headDrawing = [ ( Colors.green, { x = 366, y = 318 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 367, y = 319 } ) ]
        , headDrawing = [ ( Colors.green, { x = 367, y = 319 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 368, y = 319 } ) ]
        , headDrawing = [ ( Colors.green, { x = 368, y = 319 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 369, y = 320 } ) ]
        , headDrawing = [ ( Colors.green, { x = 369, y = 320 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 370, y = 320 } ) ]
        , headDrawing = [ ( Colors.green, { x = 370, y = 320 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 371, y = 321 } ) ]
        , headDrawing = [ ( Colors.green, { x = 371, y = 321 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 371, y = 321 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 372, y = 322 } ) ]
        , headDrawing = [ ( Colors.green, { x = 372, y = 322 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 373, y = 323 } ) ]
        , headDrawing = [ ( Colors.green, { x = 373, y = 323 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 374, y = 323 } ) ]
        , headDrawing = [ ( Colors.green, { x = 374, y = 323 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 375, y = 324 } ) ]
        , headDrawing = [ ( Colors.green, { x = 375, y = 324 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 376, y = 324 } ) ]
        , headDrawing = [ ( Colors.green, { x = 376, y = 324 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 377, y = 325 } ) ]
        , headDrawing = [ ( Colors.green, { x = 377, y = 325 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 377, y = 325 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 378, y = 326 } ) ]
        , headDrawing = [ ( Colors.green, { x = 378, y = 326 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 379, y = 326 } ) ]
        , headDrawing = [ ( Colors.green, { x = 379, y = 326 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 380, y = 327 } ) ]
        , headDrawing = [ ( Colors.green, { x = 380, y = 327 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 381, y = 327 } ) ]
        , headDrawing = [ ( Colors.green, { x = 381, y = 327 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 382, y = 328 } ) ]
        , headDrawing = [ ( Colors.green, { x = 382, y = 328 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 383, y = 328 } ) ]
        , headDrawing = [ ( Colors.green, { x = 383, y = 328 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 383, y = 329 } ) ]
        , headDrawing = [ ( Colors.green, { x = 383, y = 329 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 384, y = 329 } ) ]
        , headDrawing = [ ( Colors.green, { x = 384, y = 329 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 385, y = 330 } ) ]
        , headDrawing = [ ( Colors.green, { x = 385, y = 330 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 386, y = 330 } ) ]
        , headDrawing = [ ( Colors.green, { x = 386, y = 330 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 387, y = 331 } ) ]
        , headDrawing = [ ( Colors.green, { x = 387, y = 331 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 388, y = 331 } ) ]
        , headDrawing = [ ( Colors.green, { x = 388, y = 331 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 389, y = 332 } ) ]
        , headDrawing = [ ( Colors.green, { x = 389, y = 332 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 389, y = 332 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 390, y = 333 } ) ]
        , headDrawing = [ ( Colors.green, { x = 390, y = 333 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 391, y = 333 } ) ]
        , headDrawing = [ ( Colors.green, { x = 391, y = 333 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 392, y = 334 } ) ]
        , headDrawing = [ ( Colors.green, { x = 392, y = 334 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 393, y = 334 } ) ]
        , headDrawing = [ ( Colors.green, { x = 393, y = 334 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 394, y = 335 } ) ]
        , headDrawing = [ ( Colors.green, { x = 394, y = 335 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 395, y = 335 } ) ]
        , headDrawing = [ ( Colors.green, { x = 395, y = 335 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 395, y = 336 } ) ]
        , headDrawing = [ ( Colors.green, { x = 395, y = 336 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 396, y = 336 } ) ]
        , headDrawing = [ ( Colors.green, { x = 396, y = 336 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 397, y = 337 } ) ]
        , headDrawing = [ ( Colors.green, { x = 397, y = 337 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 398, y = 337 } ) ]
        , headDrawing = [ ( Colors.green, { x = 398, y = 337 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 399, y = 338 } ) ]
        , headDrawing = [ ( Colors.green, { x = 399, y = 338 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 400, y = 338 } ) ]
        , headDrawing = [ ( Colors.green, { x = 400, y = 338 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 401, y = 339 } ) ]
        , headDrawing = [ ( Colors.green, { x = 401, y = 339 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 401, y = 339 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 402, y = 340 } ) ]
        , headDrawing = [ ( Colors.green, { x = 402, y = 340 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 403, y = 340 } ) ]
        , headDrawing = [ ( Colors.green, { x = 403, y = 340 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 404, y = 341 } ) ]
        , headDrawing = [ ( Colors.green, { x = 404, y = 341 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 405, y = 341 } ) ]
        , headDrawing = [ ( Colors.green, { x = 405, y = 341 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 406, y = 342 } ) ]
        , headDrawing = [ ( Colors.green, { x = 406, y = 342 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 407, y = 342 } ) ]
        , headDrawing = [ ( Colors.green, { x = 407, y = 342 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 408, y = 343 } ) ]
        , headDrawing = [ ( Colors.green, { x = 408, y = 343 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 408, y = 343 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 409, y = 344 } ) ]
        , headDrawing = [ ( Colors.green, { x = 409, y = 344 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 410, y = 344 } ) ]
        , headDrawing = [ ( Colors.green, { x = 410, y = 344 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 411, y = 345 } ) ]
        , headDrawing = [ ( Colors.green, { x = 411, y = 345 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 412, y = 345 } ) ]
        , headDrawing = [ ( Colors.green, { x = 412, y = 345 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 413, y = 346 } ) ]
        , headDrawing = [ ( Colors.green, { x = 413, y = 346 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 414, y = 346 } ) ]
        , headDrawing = [ ( Colors.green, { x = 414, y = 346 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 414, y = 347 } ) ]
        , headDrawing = [ ( Colors.green, { x = 414, y = 347 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 415, y = 347 } ) ]
        , headDrawing = [ ( Colors.green, { x = 415, y = 347 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 416, y = 348 } ) ]
        , headDrawing = [ ( Colors.green, { x = 416, y = 348 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 417, y = 349 } ) ]
        , headDrawing = [ ( Colors.green, { x = 417, y = 349 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 418, y = 349 } ) ]
        , headDrawing = [ ( Colors.green, { x = 418, y = 349 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 419, y = 350 } ) ]
        , headDrawing = [ ( Colors.green, { x = 419, y = 350 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 420, y = 350 } ) ]
        , headDrawing = [ ( Colors.green, { x = 420, y = 350 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 420, y = 351 } ) ]
        , headDrawing = [ ( Colors.green, { x = 420, y = 351 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 421, y = 351 } ) ]
        , headDrawing = [ ( Colors.green, { x = 421, y = 351 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 422, y = 352 } ) ]
        , headDrawing = [ ( Colors.green, { x = 422, y = 352 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 423, y = 352 } ) ]
        , headDrawing = [ ( Colors.green, { x = 423, y = 352 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 424, y = 353 } ) ]
        , headDrawing = [ ( Colors.green, { x = 424, y = 353 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 425, y = 353 } ) ]
        , headDrawing = [ ( Colors.green, { x = 425, y = 353 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 426, y = 354 } ) ]
        , headDrawing = [ ( Colors.green, { x = 426, y = 354 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 426, y = 354 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 427, y = 355 } ) ]
        , headDrawing = [ ( Colors.green, { x = 427, y = 355 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 428, y = 355 } ) ]
        , headDrawing = [ ( Colors.green, { x = 428, y = 355 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 429, y = 356 } ) ]
        , headDrawing = [ ( Colors.green, { x = 429, y = 356 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 430, y = 356 } ) ]
        , headDrawing = [ ( Colors.green, { x = 430, y = 356 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 431, y = 357 } ) ]
        , headDrawing = [ ( Colors.green, { x = 431, y = 357 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 432, y = 357 } ) ]
        , headDrawing = [ ( Colors.green, { x = 432, y = 357 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 432, y = 358 } ) ]
        , headDrawing = [ ( Colors.green, { x = 432, y = 358 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 433, y = 358 } ) ]
        , headDrawing = [ ( Colors.green, { x = 433, y = 358 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 434, y = 359 } ) ]
        , headDrawing = [ ( Colors.green, { x = 434, y = 359 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 435, y = 359 } ) ]
        , headDrawing = [ ( Colors.green, { x = 435, y = 359 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 436, y = 360 } ) ]
        , headDrawing = [ ( Colors.green, { x = 436, y = 360 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 437, y = 360 } ) ]
        , headDrawing = [ ( Colors.green, { x = 437, y = 360 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 438, y = 361 } ) ]
        , headDrawing = [ ( Colors.green, { x = 438, y = 361 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 438, y = 361 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 439, y = 362 } ) ]
        , headDrawing = [ ( Colors.green, { x = 439, y = 362 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 440, y = 362 } ) ]
        , headDrawing = [ ( Colors.green, { x = 440, y = 362 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 441, y = 363 } ) ]
        , headDrawing = [ ( Colors.green, { x = 441, y = 363 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 442, y = 363 } ) ]
        , headDrawing = [ ( Colors.green, { x = 442, y = 363 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 443, y = 364 } ) ]
        , headDrawing = [ ( Colors.green, { x = 443, y = 364 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 444, y = 364 } ) ]
        , headDrawing = [ ( Colors.green, { x = 444, y = 364 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 445, y = 365 } ) ]
        , headDrawing = [ ( Colors.green, { x = 445, y = 365 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 445, y = 365 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 446, y = 366 } ) ]
        , headDrawing = [ ( Colors.green, { x = 446, y = 366 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 447, y = 366 } ) ]
        , headDrawing = [ ( Colors.green, { x = 447, y = 366 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 448, y = 367 } ) ]
        , headDrawing = [ ( Colors.green, { x = 448, y = 367 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 449, y = 367 } ) ]
        , headDrawing = [ ( Colors.green, { x = 449, y = 367 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 450, y = 368 } ) ]
        , headDrawing = [ ( Colors.green, { x = 450, y = 368 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 451, y = 368 } ) ]
        , headDrawing = [ ( Colors.green, { x = 451, y = 368 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 451, y = 369 } ) ]
        , headDrawing = [ ( Colors.green, { x = 451, y = 369 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 452, y = 369 } ) ]
        , headDrawing = [ ( Colors.green, { x = 452, y = 369 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 453, y = 370 } ) ]
        , headDrawing = [ ( Colors.green, { x = 453, y = 370 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 454, y = 370 } ) ]
        , headDrawing = [ ( Colors.green, { x = 454, y = 370 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 455, y = 371 } ) ]
        , headDrawing = [ ( Colors.green, { x = 455, y = 371 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 456, y = 371 } ) ]
        , headDrawing = [ ( Colors.green, { x = 456, y = 371 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 457, y = 372 } ) ]
        , headDrawing = [ ( Colors.green, { x = 457, y = 372 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 457, y = 372 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 458, y = 373 } ) ]
        , headDrawing = [ ( Colors.green, { x = 458, y = 373 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 459, y = 373 } ) ]
        , headDrawing = [ ( Colors.green, { x = 459, y = 373 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 460, y = 374 } ) ]
        , headDrawing = [ ( Colors.green, { x = 460, y = 374 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 461, y = 374 } ) ]
        , headDrawing = [ ( Colors.green, { x = 461, y = 374 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 462, y = 375 } ) ]
        , headDrawing = [ ( Colors.green, { x = 462, y = 375 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 463, y = 376 } ) ]
        , headDrawing = [ ( Colors.green, { x = 463, y = 376 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 463, y = 376 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 464, y = 377 } ) ]
        , headDrawing = [ ( Colors.green, { x = 464, y = 377 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 465, y = 377 } ) ]
        , headDrawing = [ ( Colors.green, { x = 465, y = 377 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 466, y = 378 } ) ]
        , headDrawing = [ ( Colors.green, { x = 466, y = 378 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 467, y = 378 } ) ]
        , headDrawing = [ ( Colors.green, { x = 467, y = 378 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 468, y = 379 } ) ]
        , headDrawing = [ ( Colors.green, { x = 468, y = 379 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 469, y = 379 } ) ]
        , headDrawing = [ ( Colors.green, { x = 469, y = 379 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 469, y = 380 } ) ]
        , headDrawing = [ ( Colors.green, { x = 469, y = 380 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 470, y = 380 } ) ]
        , headDrawing = [ ( Colors.green, { x = 470, y = 380 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 471, y = 381 } ) ]
        , headDrawing = [ ( Colors.green, { x = 471, y = 381 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 472, y = 381 } ) ]
        , headDrawing = [ ( Colors.green, { x = 472, y = 381 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 473, y = 382 } ) ]
        , headDrawing = [ ( Colors.green, { x = 473, y = 382 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 474, y = 382 } ) ]
        , headDrawing = [ ( Colors.green, { x = 474, y = 382 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 475, y = 383 } ) ]
        , headDrawing = [ ( Colors.green, { x = 475, y = 383 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 475, y = 383 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 476, y = 384 } ) ]
        , headDrawing = [ ( Colors.green, { x = 476, y = 384 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 477, y = 384 } ) ]
        , headDrawing = [ ( Colors.green, { x = 477, y = 384 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 478, y = 385 } ) ]
        , headDrawing = [ ( Colors.green, { x = 478, y = 385 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 479, y = 385 } ) ]
        , headDrawing = [ ( Colors.green, { x = 479, y = 385 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 480, y = 386 } ) ]
        , headDrawing = [ ( Colors.green, { x = 480, y = 386 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 481, y = 386 } ) ]
        , headDrawing = [ ( Colors.green, { x = 481, y = 386 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 482, y = 387 } ) ]
        , headDrawing = [ ( Colors.green, { x = 482, y = 387 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 482, y = 387 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 483, y = 388 } ) ]
        , headDrawing = [ ( Colors.green, { x = 483, y = 388 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 484, y = 388 } ) ]
        , headDrawing = [ ( Colors.green, { x = 484, y = 388 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 485, y = 389 } ) ]
        , headDrawing = [ ( Colors.green, { x = 485, y = 389 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 486, y = 389 } ) ]
        , headDrawing = [ ( Colors.green, { x = 486, y = 389 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 487, y = 390 } ) ]
        , headDrawing = [ ( Colors.green, { x = 487, y = 390 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 488, y = 390 } ) ]
        , headDrawing = [ ( Colors.green, { x = 488, y = 390 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 488, y = 391 } ) ]
        , headDrawing = [ ( Colors.green, { x = 488, y = 391 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 489, y = 391 } ) ]
        , headDrawing = [ ( Colors.green, { x = 489, y = 391 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 490, y = 392 } ) ]
        , headDrawing = [ ( Colors.green, { x = 490, y = 392 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 491, y = 392 } ) ]
        , headDrawing = [ ( Colors.green, { x = 491, y = 392 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 492, y = 393 } ) ]
        , headDrawing = [ ( Colors.green, { x = 492, y = 393 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 493, y = 393 } ) ]
        , headDrawing = [ ( Colors.green, { x = 493, y = 393 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 494, y = 394 } ) ]
        , headDrawing = [ ( Colors.green, { x = 494, y = 394 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 494, y = 394 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 495, y = 395 } ) ]
        , headDrawing = [ ( Colors.green, { x = 495, y = 395 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 496, y = 395 } ) ]
        , headDrawing = [ ( Colors.green, { x = 496, y = 395 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 497, y = 396 } ) ]
        , headDrawing = [ ( Colors.green, { x = 497, y = 396 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 498, y = 396 } ) ]
        , headDrawing = [ ( Colors.green, { x = 498, y = 396 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 499, y = 397 } ) ]
        , headDrawing = [ ( Colors.green, { x = 499, y = 397 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 500, y = 397 } ) ]
        , headDrawing = [ ( Colors.green, { x = 500, y = 397 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 500, y = 398 } ) ]
        , headDrawing = [ ( Colors.green, { x = 500, y = 398 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 501, y = 398 } ) ]
        , headDrawing = [ ( Colors.green, { x = 501, y = 398 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 502, y = 399 } ) ]
        , headDrawing = [ ( Colors.green, { x = 502, y = 399 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 503, y = 399 } ) ]
        , headDrawing = [ ( Colors.green, { x = 503, y = 399 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 504, y = 400 } ) ]
        , headDrawing = [ ( Colors.green, { x = 504, y = 400 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 505, y = 400 } ) ]
        , headDrawing = [ ( Colors.green, { x = 505, y = 400 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 506, y = 401 } ) ]
        , headDrawing = [ ( Colors.green, { x = 506, y = 401 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 506, y = 402 } ) ]
        , headDrawing = [ ( Colors.green, { x = 506, y = 402 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 507, y = 402 } ) ]
        , headDrawing = [ ( Colors.green, { x = 507, y = 402 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 508, y = 403 } ) ]
        , headDrawing = [ ( Colors.green, { x = 508, y = 403 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 509, y = 403 } ) ]
        , headDrawing = [ ( Colors.green, { x = 509, y = 403 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 510, y = 404 } ) ]
        , headDrawing = [ ( Colors.green, { x = 510, y = 404 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 511, y = 404 } ) ]
        , headDrawing = [ ( Colors.green, { x = 511, y = 404 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 512, y = 405 } ) ]
        , headDrawing = [ ( Colors.green, { x = 512, y = 405 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 512, y = 405 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 513, y = 406 } ) ]
        , headDrawing = [ ( Colors.green, { x = 513, y = 406 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 514, y = 406 } ) ]
        , headDrawing = [ ( Colors.green, { x = 514, y = 406 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 515, y = 407 } ) ]
        , headDrawing = [ ( Colors.green, { x = 515, y = 407 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 516, y = 407 } ) ]
        , headDrawing = [ ( Colors.green, { x = 516, y = 407 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 517, y = 408 } ) ]
        , headDrawing = [ ( Colors.green, { x = 517, y = 408 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 518, y = 408 } ) ]
        , headDrawing = [ ( Colors.green, { x = 518, y = 408 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 519, y = 409 } ) ]
        , headDrawing = [ ( Colors.green, { x = 519, y = 409 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 519, y = 409 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 520, y = 410 } ) ]
        , headDrawing = [ ( Colors.green, { x = 520, y = 410 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 521, y = 410 } ) ]
        , headDrawing = [ ( Colors.green, { x = 521, y = 410 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 522, y = 411 } ) ]
        , headDrawing = [ ( Colors.green, { x = 522, y = 411 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 523, y = 411 } ) ]
        , headDrawing = [ ( Colors.green, { x = 523, y = 411 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 524, y = 412 } ) ]
        , headDrawing = [ ( Colors.green, { x = 524, y = 412 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 525, y = 412 } ) ]
        , headDrawing = [ ( Colors.green, { x = 525, y = 412 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 525, y = 413 } ) ]
        , headDrawing = [ ( Colors.green, { x = 525, y = 413 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 526, y = 413 } ) ]
        , headDrawing = [ ( Colors.green, { x = 526, y = 413 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 527, y = 414 } ) ]
        , headDrawing = [ ( Colors.green, { x = 527, y = 414 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 528, y = 414 } ) ]
        , headDrawing = [ ( Colors.green, { x = 528, y = 414 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 529, y = 415 } ) ]
        , headDrawing = [ ( Colors.green, { x = 529, y = 415 } ) ]
        }
    , DrawSomething
        { bodyDrawing = [ ( Colors.green, { x = 530, y = 415 } ) ]
        , headDrawing = [ ( Colors.green, { x = 530, y = 415 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 531, y = 416 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 531, y = 416 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 532, y = 417 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 533, y = 417 } ) ]
        }
    , DrawSomething
        { bodyDrawing = []
        , headDrawing = [ ( Colors.green, { x = 534, y = 418 } ) ]
        }
    ]


frameDeltaInMs : FrameTime
frameDeltaInMs =
    1000 / toFloat refreshRate


refreshRate : Int
refreshRate =
    60
