# <Feature name> `<feature>`

*Content last changed at commit `<short sha>` (committed <YYYY-MM-DD>). Checked against the commit on the [home page](<relative link to the wiki's README.md>).*

<!-- For the business and product team: no class names, file paths, endpoints or
     settings anywhere on this page. Link glossary terms on first use. Examples must
     obey the page's own rules, and times must agree with other pages and sketches. -->
<!-- Brief: no heading of its own on purpose; it sits right under the title so
     a reader who stops here still knows the answer. The feature ID on the
     title addresses the title and this brief together. -->

<2–4 sentences. Name the product. Say what this feature lets which users do,
and the most important limit or exception. Business language only.>

*For engineers: [how it works](technical.md)* · *Status: [progress](<relative link to progress.md>)*
<!-- Status part: only when progress.md exists and lists this feature. -->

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

## <Sub-feature name> `<feature>.<sub-slug>`
<!-- optional: one H2 per sub-feature; repeat as needed. If it needs more
     than one diagram or runs past ~60 lines, give it its own page,
     <sub-slug>.md in this folder, and leave a 2-sentence summary with a
     link here. -->

<Brief of the sub-feature.>

### User journey `<feature>.<sub-slug>.journey`
<!-- optional: only if it differs from the main journey -->

## Rules and edge cases `<feature>.rules`
<!-- optional: omit if empty -->

### <Question a reader would ask, e.g. "What happens if the card is declined?"> `<feature>.rules.<question-slug>`

<Answer, with why.>

## Related `<feature>.related`
<!-- optional: omit if empty -->

- [<Feature name>](<../other-feature/README.md>): <how it relates>

## Open questions `<feature>.open-questions`
<!-- optional: omit if empty. Product questions only; code-level ones go on the
     technical page. -->

- <A guess that matters and needs confirming, or a decision someone has to make.>

## Team notes `<feature>.team-notes`
<!-- optional. Written by people. The skill never edits this section. -->
