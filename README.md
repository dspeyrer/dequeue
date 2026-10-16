# dequeue

This is a (work-in-progress) query system for [AniList](https://anilist.co/home)
data using its GraphQL API.

The goal is to provide a way to construct complex queries on the client side which
can potentially pull from all over the GraphQL API, and to pipeline and batch API
requests as much as possible. Further, we want to to cache everything we get in
order to perform as many data lookups on the partial client-side mirror of the
as possible.

The query language is a simple custom functional programming language. This allows
the query engine to optimize its requests as much as I'm willing to optimize the
query engine, as rather than operating as a simple JavaScript library which can
only perform requests and cache results, it knows the full shape of the output data
and can handle concurrent requests for the user.

Here is the BNF of the query language, simplifying some details like literals,
whitespace, and identifiers:

```ebnf
<expr> ::=
  "(" <expr> ")"
  | <ident>
  | <literal>
  | "::" <ident> <binding>
  | <expr> <expr>

<binding> ::=
  "->" <expr>
  | "=" <expr> ";" <expr>
```

An entire query is simply a single `<expr>` which is evaluated. An identifier is (for now)
any sequence of non-whitespace tokens, and a literal is either a numeric literal which can
fit in a JavaScript number, or a Unicode string escaped according to JSON.
