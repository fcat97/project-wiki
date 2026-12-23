# Project kinds: how to survey a codebase

How to find a project's features quickly, by kind of project, without reading
every file. A project can be several kinds at once (a monorepo with a mobile
app and services): survey each part and combine them into one outline.

## Protected files

List them first, before opening any config file: `before-writing.md`, check 1.
Setting names come from the code that reads them, typed declarations, `*.example`
files and docs, never from a protected file.

## Detecting the kind

Look at the repository root and one or two levels down:

| Signal | Suggests |
|---|---|
| `package.json` with React, Vue, Angular, Svelte, Next, Nuxt; `index.html`; `src/pages`, `src/routes`, `app/` routes | Web frontend |
| `AndroidManifest.xml`, `build.gradle(.kts)` with an Android application plugin | Android app |
| `*.xcodeproj`, `Info.plist`, `*.swift` with `@main App` | iOS / macOS app |
| `pubspec.yaml` (Flutter), `app.json` / `react-native` dependency | Cross-platform mobile app |
| Electron, Tauri, Compose Desktop dependencies | Desktop app |
| Controllers, handlers, routers (Express, Fastify, Spring, Ktor, Django, Flask, FastAPI, Rails, Laravel, Go `net/http`, ASP.NET); `openapi.yaml` | Backend service |
| `docker-compose.yml`, Kubernetes manifests, Helm charts, several folders each with its own build file and `Dockerfile` | Several services |
| A `bin` entry, `main` with argument parsing, `cmd/` | Command-line tool |
| Only a library API, published package metadata | Library |
| Terraform, Pulumi, Ansible | Infrastructure |

## Frontend

- **Features come from** navigation: the router configuration, navigation
  graphs, page/screen folders, menu and tab definitions. A group of screens
  that serve one user goal is one feature (browse menu, place order, track
  order). A screen's secondary mode or a distinct option inside it is a
  sub-feature.
- **Screens:** list the main screens per feature. Their layouts and labels
  come from layout files, components and string resources
  (`strings.xml`, `Localizable.strings`, i18n JSON).
- **Deeplinks and routes:**
  - Android: `<intent-filter>` entries with `<data android:scheme/host/path…>`
    in `AndroidManifest.xml`; navigation graph `<deepLink>` elements;
    `assetlinks.json` for app links.
  - iOS: URL types (`CFBundleURLTypes`) in `Info.plist`; associated domains in
    the entitlements file; `apple-app-site-association`; `onOpenURL` handlers.
  - Flutter / React Native: the router's path definitions and linking config.
  - Web: the router's path table (`/orders/:id`).
- **Flows:** if the frontend calls a backend that's not in this repository,
  show it as an external participant in the feature's journey, not as a
  request-flow section.

## Backend

- **Features come from** endpoints, handlers, jobs and message consumers,
  **grouped by business capability**, not by controller or folder. Five
  endpoints about orders (create, cancel, list, get, update) are one
  feature, "Ordering", with sub-features where the behaviour differs
  meaningfully (cancelling has its own rules).
- **API specs** (`openapi.yaml`, `*.proto`, GraphQL schemas) are the fastest
  map of what a service offers.
- **Request flow** per main operation: entry point → validation and auth →
  business logic → data stores and external calls → response. Read just
  enough code along that path to describe it; don't document every hop.
- **Background work** (scheduled jobs, queue consumers, webhooks received) is
  a feature too. Its flow starts with the trigger.

## Microservices in one repo

- One wiki for the whole repository.
- Each service gets a topic folder. Find services from `docker-compose`,
  Kubernetes/Helm manifests, or top-level folders that each have their own
  build file and entry point.
- **Connections:** outgoing HTTP or gRPC clients and their base URLs or
  service names, message topics and queues published and consumed, shared
  databases, and environment variables naming other services.
- A feature whose journey crosses services (place order → order service →
  kitchen service) is **one** topic; its technical page has the cross-service
  sequence diagram, and every service involved links to it.
- The system overview gets the service map.

## Service in its own repo

- The wiki covers only this repository.
- Other services appear as external participants in diagrams and as rows in
  "What it connects to", inferred from clients, API specs,
  message topics and configuration. Don't read other repositories.
- Note in the brief which other services it depends on, by name.

## Other projects

- **CLI tools:** features are the commands or tasks a user performs. The
  journey is the task ("export last month's report"); the flow is command →
  result, including the main error.
- **Libraries:** features are the capabilities the library offers its users
  (developers). The journey is how a developer uses it; keep the code policy:
  describe the API in words; an excerpt only when extremely needed.
- **Infrastructure:** features are the environments and capabilities it sets
  up ("a staging environment with nightly data refresh"). Flows are
  deployment or request paths through the infrastructure.
- Adapt the page shape rather than refusing; omit sections that don't apply.

## Modules, settings and deployment

For technical pages and the system overview:

- **Modules:** read the workspace or root build file (`settings.gradle`,
  `package.json` workspaces, `pnpm-workspace.yaml`, `go.work`, `Cargo.toml`,
  `*.sln`), then each module's own build file for what it depends on. One line
  each is enough: what it is for and who uses it.
- **Settings:** search code for reads (`process.env`, `import.meta.env`, `env.NAME`
  in Workers, `System.getenv`, `BuildConfig`, `os.environ`, `os.Getenv`,
  `@Value`, `ENV` and `ARG` in Dockerfiles, `environment:` in compose files) and
  typed declarations of them. Command-line options and saved preferences count too,
  when people running the program change them. Leave out settings only tests use.
- **Outside systems:** SDKs in build files, HTTP clients and their base addresses,
  webhooks received.
- **Deployment:** deploy config that isn't protected, CI workflows, and the guide
  that explains it. Link the guide to the right heading.
- **Tests:** the test folder or file that covers the topic's main behaviour, and
  fakes used instead of outside systems.

## Finding existing docs

Search for and read, in this order: the root `README`, `docs/` (and `doc/`,
`documentation/`), architecture decision records (`adr/`, `decisions/`),
product requirements or specs (`prd`, `spec`, `requirements` in file
names), API specs, `CONTRIBUTING`, changelogs, notes folders, and comments
at the top of key modules that explain intent. Record each doc you use in
`doc_sources` in `wiki.yaml`. Specs, plans, decision records and deployment
guides are also linked from the technical page of the topic they shaped, with a
state (`wiki-format.md`, Specs and plans).

Docs are for the *why* and *who*. If a doc describes behaviour, check the
code: when they disagree, the page describes the code and lists the
contradiction.

## Sizing the outline

The default is **summary level**:

- Group features by business capability into **areas** (Ordering, Kitchen,
  Accounts, Payments). Aim for roughly **10–40 topics** in total.
- One diagram per **main** flow, not per endpoint; a wireframe per **main**
  screen.
- A large project whose natural list is far over 40 features: merge closely
  related features into one topic with sub-features, and group areas more
  broadly. Mention in the outline that the user can ask to split any of them.
- A tiny project may have fewer than 10 topics; don't invent features.
- Go exhaustive (every screen, every endpoint) only when the user asks.

**Survey without reading everything:** use the directory tree, build files,
router tables, API specs, manifests, and file and class names first; open
code files only to confirm what a feature does or to trace a main flow.
On large repositories, exclude vendored, generated and dependency folders
(`node_modules`, `vendor`, `build`, `dist`, `.gradle`, `Pods`) from every
search.
