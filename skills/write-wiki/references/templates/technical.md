# <Topic name>, for engineers `<topic>.tech`

*Content last changed at commit `<short sha>` (committed <YYYY-MM-DD>). Checked against the commit on the [home page](<relative link to the wiki's README.md>).*

*What it does for users: [<Topic name>](README.md)*

<!-- Readable in ten minutes by an engineer in their first week: 400–700 words
     outside diagrams. Diagrams and
     tables first. Main topics only: no function-by-function description. Link
     to specs, plans and guides instead of retelling them. Omit sections that
     don't apply. For a service, <topic> is svc.<service>. -->

<In one minute: 2–3 sentences on how it works, naming the programs involved.>

<!-- Only when the names really differ: -->
| You may also see | It means |
|---|---|
| <folder name, cloud name or older name> | <what it refers to> |

## Where to start `<topic>.where`

Open `<file>` first: <why>.

- `<file or folder>`: <a few words; at most five entries>

## The parts, and where each runs `<topic>.parts`

<Mermaid flowchart: one subgraph per running program, its main modules inside,
arrows labelled with what flows. One-sentence takeaway below it.>

| Part | What it is for | Where |
|---|---|---|
| <program or module> | <one line> | `<folder>` |

## How it works, step by step `<topic>.flow`

<Mermaid sequenceDiagram from the request or trigger to the result, with the main
failure path. Takeaway, then other failures in a sentence each. If another topic
owns this flow, link to it instead. Show checks in the order the code makes them, and
every timer or notification the README mentions.>

## What it connects to `<topic>.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| <service or outside system> | <calls / called by> | <request / event / queue / shared data> | <reason> | <what happens> |

## Settings and secrets `<topic>.settings`

<!-- Full rows only for settings whose home is this topic. For the rest: name,
     effect here, link to the full row. -->

| Name | What it does | Default (set in) | Without it | Where to set it | Secret |
|---|---|---|---|---|---|
| `<NAME>` | <effect> | <value> (`<file>`) | <what happens, if there is no default> | <file or console> | <no, or "yes: ask …"> |

## Run and test `<topic>.tests`

- <Main tests>: [<path>](<relative link>): <what they cover>
- <What can be faked locally, and how>

## Deploy `<topic>.deploy`

<What is deployed and where it runs. For a feature: "Ships with the [Order
service](…)".> Guide: [<title>](<relative link>) (<state>).

## Decisions `<topic>.decisions`

- **<What was chosen>**: <why>. [<spec or record>](<relative link>)
- **Built differently from the spec:** <what, and where the code shows it>

## Specs and plans `<topic>.specs`

| Document | What you'll find | State |
|---|---|---|
| [<title>](<relative link>) | <one line> | <Current / Partly outdated: what / Replaced by … / Not built / Not checked> |

## Sources `<topic>.sources`
<!-- Usually omitted. Only what supports a claim and isn't named above. -->

- `<code path or doc>`: <what it showed>

## Open questions for engineers `<topic>.tech-questions`

- <"The spec says …, the code does …", stale code, or something unclear.>
