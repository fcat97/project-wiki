# Connections

What each topic relies on, recorded in `wiki.yaml` so a tool can draw the map. Pages
explain a connection to people; `wiki.yaml` records it once, in a fixed form.

## Schema

```yaml
project: {id: tiffin, title: "Tiffin"}    # id: unique across the owner's repositories
externals:                                # systems run by someone else
  - {id: ext.payroll, title: "Payroll"}
features:
  - id: place-order
    connections:
      - {to: svc.order, how: request, why: "place and cancel orders", if_down: "nobody can order"}
      - {to: ext.payroll, how: file, why: "deduct the cost from salaries"}
      - {to: other-project/menu, how: data, why: "today's dishes", unconfirmed: true}
      - {to: "project:helper", how: request, why: "suggests dishes"}
    not_connected: [daily-menu]           # removed by a person; don't propose again
```

- **One line per connection**, exactly in this `{…}` form, at most one per target. If a
  topic uses the target in several ways, record the main one and cover the rest in `why`.
- **`to`** is a topic ID or an `ext.` ID in this wiki, `<project id>/<topic id>` for a topic in
  another repository, or `"project:<project id>"` for another repository as a whole.
  Never a section ID.
- **`why`** is required, in double quotes, under 12 words, in business language.
- **`if_down`** is optional: what people notice when the target stops. In double quotes.
- **`unconfirmed: true`** marks a guess, like `*(unconfirmed)*` on a page.
- **`by_hand: true`** marks an entry a person wrote or changed.
- **`connections: []` means you checked and found none.** No `connections` key means nobody
  has checked yet. Never write `[]` for a topic you didn't check.
- Services take the same keys. `system-overview` never has `connections`.
- `project`, `ext.` and topic IDs never change and are never reused. For an external, use the
  provider's plain name (`ext.google-drive`), so several repositories name it the same way.

| `how` | Use it when the topic |
|---|---|
| `request` | asks the target for something and gets an answer |
| `event` | reacts to messages the target sends |
| `data` | reads data the target creates or keeps |
| `library` | is built with, or loads, code from another of the owner's repositories |
| `file` | exchanges files with the target |
| `opens` | sends people to the target's screen |
| `runs-in` | has its own code running inside that service |

## What counts

- **A relies on B if A uses B directly to do part of its job.** Record it on A only. "Used
  by" is worked out by whoever reads the file.
- **For an event, the receiver relies on the sender.** If each reacts to the other's events,
  each records its own connection.
- **Direct only.** If A reaches C through B, A records B, and B records C.
- **Startup wiring isn't a connection** when the topic already relies on the one that does the
  setup. An app that only hands a model list to the embedded engine at startup records the
  embedding, not the model library.
- **A mention isn't a connection.** Two pages that link to each other prove nothing: there
  must be something in the code from the table above.
- **Not connections:** a topic's own database and storage, third-party code libraries, and
  modules of this repository.
- **An external can't record anything itself,** so record it here whichever side starts.

## Finding them

1. For each topic, look at its outgoing calls, the events it subscribes to, data it reads that
   another topic owns, screens it opens, files it exchanges, and code from the owner's other
   repositories. The `.connections` and `.related` sections are good leads; the code decides.
2. **Read this repository only.** Evidence of another repository is a dependency, a bundled
   library, an address or a doc. Use `project:<id>`, and `<project id>/<topic id>` only when
   the user names the topic. If you don't know the other project's ID, ask in the outline or plan.
3. Mark a connection you infer but can't see in the code `unconfirmed: true`.
4. Every `svc.` ID a feature connects to must also be in its `services`, which lists all
   services involved, even indirectly.
5. **Pages must agree.** Every connection appears on its topic's pages: services and externals
   in `.connections` on `technical.md`, features in `.related` on the README (or in
   `.connections`). A service's "Features that rely on it" lists every feature connected to it.
   Pages may list more, such as incoming calls and databases.

Show connections for approval in this form, one topic per block:

```
place-order
  → svc.order           request   place and cancel orders
  → ext.payroll         file      deduct the cost from salaries   (guess)
order-tracking          none found
```

## People's corrections

The page diff in `before-writing.md`, check 3, leaves `wiki.yaml` out, so compare
`connections`, `not_connected` and `externals` in `git show W:WIKI/wiki.yaml` with `HEAD`:

- **Added or changed by a person:** set `by_hand: true` and keep it as it is.
- **Deleted by a person:** add its target to that topic's `not_connected`. Never propose it
  again unless the user asks for it.
- **`unconfirmed` removed:** that confirms it. Keep it removed.
- **The code behind a `by_hand` connection changed:** the code wins. Quote the old entry in the
  report.

## Adding them to an existing wiki

For "add connections":

1. Do the checks in `before-writing.md`.
2. If anything other than `docs/deployments.yaml` and the wiki changed since `source.commit`,
   run the update workflow instead. It adds missing connections, and pages and connections
   must describe the same commit.
3. Work out the connections of every topic without a `connections` key, plus `project` and
   `externals`. The project ID defaults to the repository folder's name as a slug.
   The pages are only a lead. **Check every one in the code before you show the list**, and mark
   what you can't confirm as a guess.
4. Show the list in the form above, with the project ID, and **wait for approval**.
5. Write `wiki.yaml`, and add any row or link the pages lack. Raise `written` by 1. Add no
   changelog entry: the product didn't change.
6. Report the guesses to confirm, and suggest `docs(wiki): record connections`.
