module Main exposing (main)

import Browser
import Browser.Navigation
import Html exposing (..)
import Html.Attributes
import Html.Events exposing (..)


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

init : () -> (Model, Cmd Msg)
init _ =
  ( Model
  , Cmd.none
  )


-- UPDATE


type Msg
  = None


update : Msg -> Model -> (Model, Cmd Msg)
update msg model =
  case msg of
    None -> ( model, Cmd.none )


-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions model = Sub.batch
  [
  ]


-- VIEW


view : Model -> Browser.Document Msg
view model =
  { title = "dequeue"
  , body =
    [
      text "Hello, world!"
    ]
  }