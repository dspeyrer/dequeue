module Lang exposing (compile)


type Token
    = Sym String
    | Str String
    | Num Float
    | LParen
    | RParen
    | Equals
    | Semicolon
    | Arrow


lex : String -> List Token
lex =
    String.words
        >> List.map
            (\s ->
                case s of
                    "(" ->
                        LParen

                    ")" ->
                        RParen

                    "=" ->
                        Equals

                    ";" ->
                        Semicolon

                    "->" ->
                        Arrow

                    _ ->
                        Sym s
            )


type SyntaxNode
    = Identifier String
    | Invocation SyntaxNode SyntaxNode
    | Definition String SyntaxNode SyntaxNode
    | Function String SyntaxNode
    | StringLiteral String
    | NumberLiteral Float


asIdent : SyntaxNode -> Result String String
asIdent node =
    case node of
        Identifier x ->
            Ok x

        _ ->
            Err "expected identifier"


type ParseState
    = ParseInit
    | ParseExpr SyntaxNode
    | ParseDefn SyntaxNode
    | ParseFunc SyntaxNode


type SubExprType
    = ParenExpr
    | DefnExpr


type ParseParent
    = ParseBase
    | ParseChild SubExprType ParseStack


type alias ParseStack =
    ( ParseState, ParseParent )


pushNode : SyntaxNode -> ParseStack -> Result String ParseStack
pushNode node ( state, parent ) =
    case state of
        ParseInit ->
            Ok ( ParseExpr node, parent )

        ParseExpr arg ->
            Ok ( ParseExpr (Invocation node arg), parent )

        ParseDefn val ->
            asIdent node
                |> Result.andThen
                    (\name ->
                        case parent of
                            ParseChild DefnExpr ( ParseExpr expr, parentStack ) ->
                                Ok ( ParseExpr (Definition name val expr), parentStack )

                            _ ->
                                Err "unexpected assignment"
                    )

        ParseFunc body ->
            asIdent node |> Result.map (\arg -> ( ParseExpr (Function arg body), parent ))


parseFold : Token -> ParseStack -> Result String ParseStack
parseFold token (( state, parent ) as stack) =
    let
        acc =
            case state of
                ParseExpr x ->
                    Ok x

                _ ->
                    Err "expected expression"

        withAcc nextState =
            Result.map (\x -> ( nextState x, parent )) acc
    in
    case token of
        Sym x ->
            pushNode (Identifier x) stack

        Str x ->
            pushNode (StringLiteral x) stack

        Num x ->
            pushNode (NumberLiteral x) stack

        Arrow ->
            withAcc ParseFunc

        Equals ->
            withAcc ParseDefn

        Semicolon ->
            Ok ( ParseInit, ParseChild DefnExpr stack )

        LParen ->
            acc
                |> Result.andThen
                    (\subExpr ->
                        case parent of
                            ParseChild ParenExpr parentStack ->
                                pushNode subExpr parentStack

                            _ ->
                                Err "unexpected parentheses"
                    )

        RParen ->
            Ok ( ParseInit, ParseChild ParenExpr stack )


parse : List Token -> Result String SyntaxNode
parse nodes =
    List.foldr (parseFold >> Result.andThen) (Ok ( ParseInit, ParseBase )) nodes
        |> Result.andThen
            (\s ->
                case s of
                    ( ParseExpr e, ParseBase ) ->
                        Ok e

                    _ ->
                        Err "expected expression"
            )


compile : String -> String
compile x =
    Debug.toString (x |> lex |> parse)
