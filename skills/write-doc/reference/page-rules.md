<!-- Maintainer note: read before step 5 by a reference run and its subagents. "The page" is also in reference/page-spec.md: keep both in step. -->

## The public surface

Every way something outside the project calls into it or receives data from it: if a client written by someone else can depend on it, it is surface. Kinds met in practice:

| Surface | One section per | Inputs | Outputs and errors |
|---|---|---|---|
| HTTP API | route (method and path), admin and authenticated ones included | parameters, headers, body | statuses, bodies |
| gRPC | method of a service | request message | response message, status codes and details |
| GraphQL | query, mutation, subscription | arguments | fields with nullability, errors |
| WebSocket, server-sent events | channel or event | messages accepted | messages sent, close codes |
| Messages and events (queues, topics, webhooks sent) | message consumed or produced | payload consumed | payload produced, retries and dead letters the caller can see |
| Library | exported function, type, constant | parameters | returns, errors, panics, exceptions |
| Command-line tool | command | arguments, options, standard input | standard output and its formats, exit codes |
| Caller's configuration | key or environment variable | type, default, accepted values | what it changes, as the caller sees it |

- Code a language keeps private (Go `internal/`, an unexported symbol) is not surface.
- A surface not in the table: inputs with types, required, defaults, constraints; outputs; errors; authentication; an example.
- A command-line tool is surface too: its page gives the exact options, formats and exit codes, its functional sheet the business rules.
- **Configuration is surface only when the caller sets it**: the configuration file and environment variables of a command-line tool the user runs, the options of a library. The deployment configuration of a service is not surface: database addresses, internal hosts, pool sizes, the names of secret variables.

## How the surface is split

`.peerdoc/inventory.md`: one language line per kind that has run (`reference: English en`), then `module | feature | functional sheet | reference page | entry points | surface`. `surface` holds the page's elements: `POST /orders`, `OrderService.Create`, `orders.Create`, commands, messages, keys. A reference run updates its own columns and keeps the rest as it is.

**One row per page.** An empty cell means "not written yet"; `—` means "none". A row with `—` as its reference page has no public surface, and a reference run skips it. A reference page is known by its path, `<module>/<page>`, where `<page>` is `<feature>` or `<feature>-<part>`: the `<id>` of its working files is `<module>-<page>`, and its heading in the anomalies file and the open questions is `## <module> / <page>`.

1. If the inventory has modules and features, start from them. Each element goes to the feature that owns it.
2. If there is no inventory, take the split from the functional pages, as `## The shared inventory` of `SKILL.md` says.
3. If there is nothing, build the modules and features with the shared rules of step 5, so that a later functional run finds the split made.
4. **Each element is documented once.** When two features use it, the page of the feature that owns it documents it; the other page names it and links to that page if it exists.
5. **Surface with no feature** (a health check, metrics, a version endpoint) gets a page of its own in its module, with `—` as its functional sheet.
6. **Types that several pages use** (GraphQL types, shared message or schema types) get a page of their own, `<module>/types.md`, with its row and `—` as its functional sheet.
7. **A page of more than 15 elements is split**: `<module>/<feature>-<part>.md`, one row per part, each with its own elements, the same `feature`, and `—` as the functional sheet of the second and later parts.

The code wins: the split gives way where the surface does not fit the features.

A later run that finds an element the code exposes and that the row of an existing page lacks adds it to that row, marked `(missing)`: `GET /orders/{id}/notes (missing)`. A `(missing)` element is known to be absent from its page.

## Where the surface lives

Route tables and routers, handlers, middleware, request schemas and validators, serializers and response types, error mappers, the package's exports, `.proto` files and service implementations, GraphQL schemas and resolvers, socket and event handlers, producers and consumers with their message schemas, argument parsers, and for a tool or a library the loaders of its configuration.

## The page

````markdown
# Create and list orders
<!-- peerdoc:reference -->

One or two sentences: what this part of the surface is for.

## POST /orders

Creates an order for the authenticated customer.

Authentication: bearer token with the scope `orders:write` (see [Conventions](../conventions.md)).

**Parameters**

| Name | In | Type | Required | Default | Constraints |
|---|---|---|---|---|---|

**Request body** (`application/json`)

| Field | Type | Required | Default | Constraints |
|---|---|---|---|---|
| `items[].quantity` | integer | yes | | 1 to 99 |

**Responses**

| Status | When | Body |
|---|---|---|

**Errors**

| Status | When | Body or code |
|---|---|---|

**Example**

(a request and its response, in code blocks; values illustrative, shape from the code)
````

Line 2 of every file under `docs/reference/` is `<!-- peerdoc:reference -->`, right under the title, and never moves. A library page has the same shape, one section per exported function or type: `## <name>`, the signature in a code block, one sentence, then **Parameters**, **Returns**, **Errors** (or panics, or exceptions, in the language's terms), **Example**. A type lists its exported fields and methods. Other surfaces: one section per element, as "The public surface" says.

- **Exact, not plain.** Names, types, formats, patterns, limits and defaults as the code has them. Code is allowed. Nested fields are paths (`items[].quantity`).
- **The surface only.** No database, no internal service, no description of how a handler works. Behaviour is stated when the caller can see it: a visible side effect, idempotency, an ordering of results.
- **One element, one place.** A page names the elements owned by another page and does not repeat them. It links to that page if it exists; otherwise it names the element in plain text with the feature that owns it.
- **Shared behaviour goes to the conventions page**, when there is one. A page links to it and does not restate it. An element that departs from a convention says so on its own page.
- **An example for each callable** (route, method, function, command); none for a constant or a plain type.
- **A declared contract is a source, not the truth** (`.proto`, GraphQL schema, OpenAPI): the page says what the code does, and where the code departs from it, one line; the mechanism goes to the anomalies file.
- **Fidelity.** Only what the code confirms; a deduction is marked as one. Example values are illustrative, their shape the code's.
- **Messages.** Cite an error message only if its condition can be true and its text exists.
- **Intent.** A "why", or who uses the surface, needs a named source (README, specification, ticket, commit message). Without one, it becomes an open question.
- **Secrets.** No secret value, and no deployment wiring (see "The public surface").
- Wrap a placeholder in angle brackets in backticks outside a code block (`` `<id>` ``, `` `List<T>` ``), or it vanishes when rendered.
- No collapsed box, no Rights or Thresholds tables, no six sections: those are functional rules.
- A table with no rows is left out; an element with no input says so in one line.

## The conventions page

`docs/reference/conventions.md` holds what many elements share, so that pages do not repeat it:

| Surface | What it may hold |
|---|---|
| A server (HTTP, gRPC, GraphQL, sockets) | authentication, the error envelope, pagination, rate limits, versioning, content types, the base path if the code gives one |
| A command-line tool | global options, where the configuration is looked up, exit codes common to all commands, output conventions |
| A library | shared error types, cancellation and timeouts, safety for concurrent use |

- It exists only when the code has shared behaviour: no empty page.
- It is a row of the inventory like any page: module `—`, feature `conventions`, functional sheet `—`, reference page `docs/reference/conventions.md`; its `surface` cell the kinds of surface it covers (`HTTP, CLI`), changed only by step 7 after a commit: steps 5 and 6b keep it as it is. Its `<id>` is `conventions`, its heading in the anomalies file and the open questions `## conventions`, its commit `docs(reference): conventions`.
- One sentence at its top says that an element's page tells where it departs from a convention. It states rules as general and does not list the exceptions.
- Its specification is `reference/conventions-spec.md`, not `page-spec.md`.

## Fixing

When you fix a page, these rules apply to every round. An element a review reports, or one you meet yourself while you write the page, that the page's code exposes and that is not on this page: check it in the code, then:

| The element belongs to | You |
|---|---|
| this page | put it on the page, in the row's `surface` cell and in `## Elements` of the plan |
| a row whose page is not written yet | add it to that row's `surface` cell |
| a row whose page exists | add it to that row's `surface` cell, marked `(missing)` |
| no row | add a row for it, with no page yet |

In the last three cases, record the finding as rejected in `## Decision Log`, with that reason, and add the element to `## Owned elsewhere`, so that no later round reports it again. These are the only edits a page's subagent makes to `.peerdoc/inventory.md`. A subagent may add a `(missing)` mark; it never removes one.

## Before a new loop

A page looped again, named as argument, not approved, or with a `(missing)` element, is first put in the form of "The page", before round 1: the kind marker on line 2, the tables, an example per callable. It gets the links to the pages that exist by then.

## The plan

Built from `.peerdoc/inventory.md`. For a page:

```markdown
# Page plan: <module> / <page>

## Elements
- POST /orders

## Source areas
- path/to/area

## Owned elsewhere
- GET /orders/export (orders / export)

## Decision Log
```

`## Elements`: the page's row, `(missing)` elements as plain ones. `## Owned elsewhere`: the elements of other rows that live in the same source areas, with their page. For the conventions page: `## Surface kinds` (the kinds the page must cover after this run), `## Source areas`, `## Decision Log`.

If the file exists, refresh every section but `## Decision Log`: it holds the findings already rejected.

## The map

`docs/reference/README.md`, line 2 the kind marker: one paragraph on what the project exposes and through which kinds of surface; how a client reaches it when the code says so (a base path, an import path, a command name); the modules with links to their pages; the link to the conventions page when it exists. No glossary and no interaction diagram. Its specification is `reference/map-spec.md`.

## Open questions

`docs/reference/open-questions.md`, line 2 the kind marker, is for the maintainers: what the code cannot tell a client. Under `## <module> / <page>`, as questions: what is promised to stay stable, limits enforced outside the code (a gateway), whether an accidental-looking behaviour is meant, the page's deductions, a "why" with no source.
