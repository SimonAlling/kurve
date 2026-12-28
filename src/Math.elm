module Math exposing (fround)

import Bytes exposing (Endianness(..))
import Bytes.Decode as Decode
import Bytes.Encode as Encode


{-| <https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Math/fround>
-}
fround : Float -> Float
fround x =
    Encode.encode (Encode.float32 LE x)
        |> Decode.decode (Decode.float32 LE)
        |> Maybe.withDefault x
