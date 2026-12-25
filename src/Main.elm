module Main exposing (main)

import Browser
import Html
import Html.Attributes as HAttr
import Html.Events as HEv
import Http
import Json.Decode as Dec
import Json.Encode as Enc
import Lang
import List
import Result



-- MAIN


main : Program () Model Msg
main =
    Browser.document
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }



-- MODEL


type alias Model =
    { source : String
    , output : String
    }


exampleSource =
    """following_score = x ->
\taverage
\t( map
\t\t( @ rating )
\t\t( @ find ( @ eq x ) media )
\t\tlist
\t) following u ;

todo...
"""


init : () -> ( Model, Cmd Msg )
init _ =
    ( Model exampleSource (Lang.compile exampleSource)
    , Cmd.none
    )



-- UPDATE


type Msg
    = UpdateSource String
    | InsertTab Int Int
    | None


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        UpdateSource source ->
            ( { model | source = source, output = Lang.compile source }, Cmd.none )

        InsertTab selStart selEnd ->
            ( { model
                | source =
                    String.left selStart model.source
                        ++ "\t"
                        ++ String.dropLeft selEnd model.source
              }
            , Cmd.none
            )

        None ->
            ( model, Cmd.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.batch
        []



-- VIEW


view : Model -> Browser.Document Msg
view model =
    { title = "dequeue"
    , body =
        [ Html.textarea
            [ HAttr.value model.source
            , HAttr.spellcheck False
            , HEv.onInput UpdateSource
            , HEv.preventDefaultOn "keydown" <|
                (Dec.field "code" Dec.string
                    |> Dec.andThen
                        (\c ->
                            if c == "Tab" then
                                Dec.field "target" <|
                                    Dec.map2 (\s e -> ( InsertTab s e, True ))
                                        (Dec.field "selectionStart" Dec.int)
                                        (Dec.field "selectionEnd" Dec.int)

                            else
                                Dec.succeed ( None, False )
                        )
                )
            ]
            []
        , Html.output [] [ Html.text model.output ]
        ]
    }
