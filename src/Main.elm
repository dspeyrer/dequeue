module Main exposing (main)

import Browser
import Html
import Html.Attributes as HAttr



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
    {}


init : () -> ( Model, Cmd Msg )
init _ =
    ( Model
    , Cmd.none
    )



-- UPDATE


type Msg
    = None


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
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
        [ Html.fieldset []
            [ Html.legend [] [ Html.text "List" ]
            , Html.p []
                [ Html.text "Selects planned media from the specified user's list."
                ]
            , Html.p []
                [ Html.label [ HAttr.for "username" ] [ Html.text "Username: " ]
                , Html.input [ HAttr.placeholder "Enter username...", HAttr.id "username" ] []
                ]
            ]
        , Html.fieldset []
            [ Html.legend [] [ Html.text "Query" ]
            , Html.input [ HAttr.type_ "submit", HAttr.value "Execute" ] []
            ]
        ]
    }
