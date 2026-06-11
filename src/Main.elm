module Main exposing (main)

import Browser
import Html
import Html.Attributes as HAttr
import Html.Events as HEv
import Http
import Json.Decode as Dec
import Json.Encode as Enc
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
    { username : String
    , queryRes : Maybe (Result String QueryResult)
    }


init : () -> ( Model, Cmd Msg )
init _ =
    ( Model "" Nothing
    , Cmd.none
    )



-- UPDATE


gqlQuery : String
gqlQuery =
    """
query (
  $userName: String
) {
  MediaListCollection(
    userName: $userName
    type: ANIME
  ) {
    hasNextChunk
    lists {
      entries {
        media {
          id
          title {
            romaji
          }
        }
      }
    }
  }
}"""


query : String -> Cmd Msg
query username =
    Http.post
        { url = "https://graphql.anilist.co/"
        , body =
            Http.jsonBody
                (Enc.object
                    [ ( "query", Enc.string gqlQuery )
                    , ( "variables"
                      , Enc.object
                            [ ( "userName", Enc.string username )
                            ]
                      )
                    ]
                )
        , expect =
            Http.expectJson
                (\res ->
                    QueryResult
                        (Result.mapError
                            (\err ->
                                case err of
                                    Http.BadUrl url ->
                                        "bad url " ++ url

                                    Http.Timeout ->
                                        "timeout"

                                    Http.NetworkError ->
                                        "network error"

                                    Http.BadStatus status ->
                                        "status " ++ String.fromInt status

                                    Http.BadBody msg ->
                                        "unexpected response body: " ++ msg
                            )
                            res
                        )
                )
                decodeQueryRes
        }


type alias QueryResult =
    List (List { id : Int, title : String })


decodeQueryRes : Dec.Decoder QueryResult
decodeQueryRes =
    Dec.at [ "data", "MediaListCollection", "lists" ]
        (Dec.list
            (Dec.field "entries"
                (Dec.list
                    (Dec.map2 (\id title -> { id = id, title = title })
                        (Dec.at [ "media", "id" ] Dec.int)
                        (Dec.at [ "media", "title", "romaji" ] Dec.string)
                    )
                )
            )
        )


type Msg
    = Username String
    | Execute
    | QueryResult (Result String QueryResult)
    | None


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Username username ->
            ( { model | username = username }, Cmd.none )

        Execute ->
            ( model, query model.username )

        QueryResult res ->
            ( { model | queryRes = Just res }, Cmd.none )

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
        [ Html.form [ HEv.onSubmit Execute ]
            [ Html.fieldset []
                [ Html.legend [] [ Html.text "List" ]
                , Html.p []
                    [ Html.text "Selects planned media from the specified user's list."
                    ]
                , Html.p []
                    [ Html.label [ HAttr.for "username" ] [ Html.text "Username: " ]
                    , Html.input
                        [ HAttr.placeholder "Enter username..."
                        , HAttr.id "username"
                        , HAttr.value model.username
                        , HEv.onInput Username
                        ]
                        []
                    ]
                ]
            , Html.fieldset []
                [ Html.legend [] [ Html.text "Query" ]
                , Html.input [ HAttr.type_ "submit", HAttr.value "Execute" ] []
                ]
            ]
        ]
            ++ (case model.queryRes of
                    Just (Ok data) ->
                        [ Html.ol []
                            (List.map
                                (\x ->
                                    Html.li []
                                        [ Html.text x.title
                                        ]
                                )
                                (List.concat data)
                            )
                        ]

                    Just (Err err) ->
                        [ Html.output [] [ Html.text ("Error: " ++ err) ] ]

                    Nothing ->
                        []
               )
    }
