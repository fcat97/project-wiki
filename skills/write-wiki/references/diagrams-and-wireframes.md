# Diagrams and wireframes

Pictures explain journeys, flows and screens faster than text. Use them where
they help, keep them small, and make sure they render on GitHub, GitLab and
in Obsidian without plugins.

## Mermaid diagrams

- Use Mermaid only, in fenced blocks marked `mermaid`. No images of diagrams,
  no other diagram languages.
- Pick the type by purpose:
  - **flowchart** (`flowchart TD`) for a user journey with branches;
  - **sequenceDiagram** for a request or job, from start to finish;
  - **flowchart LR** for a service map;
  - **stateDiagram-v2** for something with a lifecycle (an order going from
    placed → preparing → ready → collected).
- Keep each diagram under about 15 nodes. If it's bigger, split it by
  sub-feature rather than cramming it.
- On a **README**, label nodes and arrows in business words ("Kitchen confirms", "Start
  indexing"), not endpoints or status codes (`POST /api/index/start`, `409`).
  Participant names in sequence diagrams may be service or component names.
  Describe failures by meaning ("Already indexing") rather than code.
- On a **technical page**, use the real names of programs and modules, so a reader
  can find them, but still say in words what flows between them.
- Put a one-sentence takeaway right under each diagram, saying what the
  reader should notice.
- Avoid characters that break Mermaid in labels: wrap labels containing
  `( ) [ ] { } : ;` or `#` in double quotes, and don't use `end` as a bare
  node name.
- At summary level, draw one diagram per **main** flow, not per endpoint.

## The parts, and where each runs

Every technical page leads with this one: a `flowchart LR` with **one
`subgraph` per running program** (an app, a service, a job), and only its main
modules inside. Most confusion for newcomers is about what runs where.

- Outside systems are rounded nodes marked "(external)"; data stores are cylinders.
- Number of main modules per program: one to four. Not every file.

```mermaid
flowchart LR
    subgraph app["Mobile app"]
        menu["ordering module"]
    end
    subgraph order["Order service"]
        rules["ordering rules"] --> slots["slot ledger"]
    end
    subgraph kitchen["Kitchen service"]
        queue["preparation queue"]
    end
    menu -->|"place order"| rules
    slots --> db[("Orders database")]
    rules -.->|"new order (event)"| queue
```

*Three programs take part; the kitchen is only told afterwards, by an event.*

## Request flows

On a technical page, the "How it works, step by step" section has a
`sequenceDiagram` that starts where the request (or trigger: a schedule, a
queue message) enters and ends where the response (or result) leaves.

- Participants: the caller (user, app, other service), the components it
  passes through in this repository, and external systems (database, payment
  provider, other services). Five to eight participants is usual.
- Show the **main failure path** with an `alt`/`else` block (payment declined,
  slot full), and describe the others in words below the diagram.
- Show asynchronous steps (events, queues) with dotted arrows (`-->>`) and say
  in the text that the caller doesn't wait for them.
- Background jobs: start the diagram with the trigger ("Every day at 06:00")
  instead of a request.

```mermaid
sequenceDiagram
    participant App as Mobile app
    participant Order as Order service
    participant Kitchen as Kitchen service
    App->>Order: Place order (menu items, slot)
    alt Slot has space
        Order-->>App: Order placed
        Order-->>Kitchen: New order (event)
    else Slot is full
        Order-->>App: Pick another slot
    end
```

*The app gets its answer immediately; the kitchen hears about the order a
moment later.*

## Service maps

In the system overview's technical page, one `flowchart LR` shows every
service in this repository and the external systems they depend on.

- Solid arrows (`-->`) for requests, dotted arrows (`-.->`) for events or
  queues, labelled with what flows ("orders", "menu updates").
- Data stores as cylinders: `db[("Orders database")]`.
- Services from other repositories and external systems as plain rounded
  nodes, marked "(external)".
- Name each service node the same as its topic, so readers can find its folder.
- A second diagram (`flowchart TB`) shows the **module map**: arrows mean "uses",
  read from the build files, never guessed. With more than about 15 modules, group
  them by product.

## Wireframes

A wireframe is a low-fidelity sketch of a screen, so a product manager can
picture it. One per **main** screen at summary level.

- **Format:** an SVG file in `assets/wireframes/<screen-slug>.svg`, linked
  from the page as an image with descriptive alt text, followed by the
  caption *Sketch, not pixel-accurate.*
- **Canvas:** `viewBox="0 0 360 640"` for mobile screens, `0 0 1280 800` for
  web and desktop.
- **First element:** a full-size white background
  `<rect width="100%" height="100%" fill="#ffffff"/>`, so the sketch stays
  legible on dark themes.
- **Style:** grey boxes (`#e5e7eb` fill, `#9ca3af` stroke), dark grey text
  (`#374151`), one accent colour at most for the primary button. Text in
  `font-family="sans-serif"`. No external fonts, images, scripts or links.
- **Content:** derive the layout from the screen's layout or component code.
  Use the screen's real labels and strings (from string resources or the
  component code), with example data where the screen shows user content.
  Leave out decoration.
- Keep it simple: header, main content blocks, primary actions. A dozen
  shapes is usually enough.
- Start from `templates/wireframe.svg`.

## Deeplinks and routes

Each screen's "Opens from" line lists how it can be reached from outside
the app: deeplinks (`tiffin://orders/{id}`), universal or app links
(`https://tiffin.example/orders/{id}`), or a web URL route
(`/orders/:id`). Write "in-app only" when there is none. Where to find them
for each platform is in `project-kinds.md` under Frontend.
