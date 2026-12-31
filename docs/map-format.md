# The map format

project-wiki records how features, services and repositories connect, in plain files you can
commit. This page is for anyone who reads those files, or writes a tool that draws a map from
them. The skill's own rules are in
[connections.md](../skills/write-wiki/references/connections.md) and
[deployments.md](../skills/write-wiki/references/deployments.md).

Worked example: [the map keys](../examples/tiffin-wiki/wiki.yaml) and
[the deployments file](../examples/tiffin-deployments.yaml) of the Tiffin project.

## Where each fact lives

| Fact | File | Written by |
|---|---|---|
| Features, services, docs, source folders | `docs/wiki/wiki.yaml` | the wiki skill |
| Connections | `docs/wiki/wiki.yaml` | the wiki skill |
| State of a feature | `docs/wiki/progress.md` | the progress skill |
| Deployed versions | `docs/deployments.yaml` | your release step |

## Connections in `wiki.yaml`

At the top level:

| Key | Type | Meaning |
|---|---|---|
| `project` | `{id, title}` | this repository; the ID is unique across your repositories |
| `externals` | list of `{id, title}` | systems run by someone else; IDs start with `ext.` |

On each entry under `features` and `services`:

| Key | Type | Meaning |
|---|---|---|
| `connections` | list, one line each | what this topic relies on |
| `not_connected` | list of targets | connections a person removed, so they aren't proposed again |
| `checked` | full commit SHA | the commit this topic describes, when it is newer than `source.commit` |

In each connection:

| Key | Needed | Meaning |
|---|---|---|
| `to` | yes | the target; see below |
| `how` | yes | `request`, `event`, `data`, `library`, `file`, `opens` or `runs-in` |
| `why` | yes | what the topic uses it for, in under 12 words |
| `if_down` | no | what people notice when the target stops |
| `unconfirmed` | no | `true` on a guess |
| `by_hand` | no | `true` when a person wrote or changed it |

`to` takes one of these forms:

| Form | Points to |
|---|---|
| `place-order`, `svc.order` | a feature or service in the same wiki |
| `ext.payroll` | an entry in `externals` |
| `other-project/menu` | a topic in the repository whose `project` ID is `other-project` |
| `project:other-project` | that repository as a whole |

**Reading it correctly**

- **"Used by" isn't stored.** Work it out by reading every connection backwards.
- **`connections: []` means none were found.** A missing key means nobody has checked. Show
  the two differently.
- For an event, the receiver is the one that relies on the sender.
- A connection with an outside system may run either way, because an outside system can't
  record its own.
- The same `ext.` ID in two repositories is the same system.
- A target in another repository may be missing or out of date. Nothing checks across
  repositories when the file is written.
- `services` is older and looser: every service involved, even indirectly.

## Deployed versions in `docs/deployments.yaml`

One entry per unit and environment, holding its latest release: `unit`, `title`, `covers`,
`environment`, `version`, `commit`, `date`, and optionally `url`.

`covers` lists topic IDs, `product:<id>`, or `project` for everything. To find a topic's version,
take the entries that cover its own ID; if there are none, those that cover its product; if there
are none, those that cover `project`. Several may apply, such as an Android and a desktop app.
With no match, the version isn't recorded.

The file says what was released, not what is running now.
