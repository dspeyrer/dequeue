# dequeue

This is a (work-in-progress) query system for [AniList](https://anilist.co/home)
data using its GraphQL API.

The goal is to provide a way to construct complex queries on the client side which
can potentially pull from all over the GraphQL API, and to pipeline and batch API
requests as much as possible. We also want to cache everything we get in order to
perform as many data lookups as possible on the partial client-side mirror of the
database, so that queries can be tweaked and prototyped live without having to go
all the way to the backend.

The query language is a simple custom functional programming language. This gives
the flexibility of a programming language, and the ability to define arbitrary
computations across the data impossible with a fixed set of filtered fields. This
also gives a major advantage over JavaScript: the query engine can optimize its
network requests as much as I'm willing to optimize the query engine. 

If the query system just acted as a JavaScript library which user code called into
to perform requests or retrieve cached results, correctly batching requests in a
general way would either impose massive usability constraints or would just be
impossible.

Here is the BNF of the query language, where each token is separated by at least one
character of whitespace:

```ebnf
<expr> ::=
  "(" <expr> ")"
  | <ident>
  | <literal>
  | "::" <ident> <binding>
  | <expr> <expr>

<binding> ::=
  "=" <expr> ";" <expr>
  | "->" <expr>
```

An entire query is simply a single `<expr>` which is evaluated. An `<ident>` is any
sequence of non-whitespace tokens which is not one of "(", ")", "::", or ";". A
`<literal>` is either a numeric literal which is parsed into a double-precision
floating-point number, or a Unicode string escaped according to JSON.