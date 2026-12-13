# <Feature name> `<feature>`

*Content last changed at commit `<short sha>` (committed <YYYY-MM-DD>). Checked against the commit on the [home page](<relative link to README.md>).*

<!-- Brief: no heading of its own on purpose; it sits right under the title so
     a reader who stops here still knows the answer. The feature ID on the
     title addresses the title and this brief together. -->

<2–4 sentences. Name the product. Say what this feature lets which users do,
and the most important limit or exception. Business language only.>

## User journey `<feature>.journey`

<The steps a user takes, in plain words, as a numbered list. Use real screen
labels and example values.>

<!-- optional: a Mermaid flowchart when the journey branches; keep under ~15
     nodes and add a one-sentence takeaway below it -->

## Screens `<feature>.screens`
<!-- optional: omit if the feature has no user interface -->

### <Screen name> `<feature>.screens.<screen-slug>`

![<Screen name> wireframe](<relative path to assets/wireframes/screen.svg>)

*Sketch, not pixel-accurate.* <One sentence on what the user does here.>

**Opens from:** <deeplink or URL route, e.g. `app://orders/{id}`, or "in-app only">

## How a request flows `<feature>.flow`
<!-- optional: omit for frontend-only features with no backend in this repo -->

<One paragraph in plain words: what comes in, who handles it, what goes out.>

<Mermaid sequenceDiagram from incoming request (or trigger, for jobs) to the
response (or result), including the main failure path.>

<One-sentence takeaway. Then the main failure paths in words, e.g. "If the
card is declined, the shopper sees … and nothing is charged.">

## <Sub-feature name> `<feature>.<sub-slug>`
<!-- optional: one H2 per sub-feature; repeat as needed. If it needs more
     than one diagram or runs past ~60 lines, give it its own page in
     features/<area>/<feature>/<sub-slug>.md and leave a 2-sentence summary
     with a link here. -->

<Brief of the sub-feature.>

### User journey `<feature>.<sub-slug>.journey`
<!-- optional: only if it differs from the main journey -->

## Rules and edge cases `<feature>.rules`
<!-- optional: omit if empty -->

### <Question a reader would ask, e.g. "What happens if the card is declined?"> `<feature>.rules.<question-slug>`

<Answer, with why, and its source.>

## Related `<feature>.related`
<!-- optional: omit if empty -->

- [<Feature or service name>](<relative link>): <how it relates>

## Where it lives `<feature>.where`

Start with `<the class a newcomer should open first>`<, and why, in a few words>.

- `<ClassOrFileName>`: <one sentence on its role in this feature>

## Sources `<feature>.sources`

- `<code path>`: <what it showed>
- [<doc title>](<relative link to the doc>): <what it states>

## Open questions and contradictions `<feature>.open-questions`
<!-- optional: omit if empty -->

- <A guess that matters and needs confirming, or "The PRD says …, but the
  code does …; this page describes the code.">

## Team notes `<feature>.team-notes`
<!-- optional. Written by people. The skill never edits this section. -->
