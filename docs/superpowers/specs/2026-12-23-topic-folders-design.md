# Topic folders and technical pages: design

*Date: 2026-12-23 · Changes the 2026-12-13 design where they differ*

## Intent

The wiki explained features to the business team only, in one flat set of
areas. Engineers also need to understand a feature quickly, even in their
first week, and a project with several products needs its features grouped by
product.

## What the owner decided

- Each feature is a folder. Its `README.md` says what the feature is, for the
  business and product team, and links to everything else, including progress.
- Technical detail sits beside it, for engineers: diagrams first, how parts
  connect, environment variables, secrets required, test, deployment, spec and
  plan links, and decisions.
- Folders are grouped by product. One main README says which product does what.
- No separate engineering folder. A service is a topic folder like a feature.
- Main topics only. No function-by-function description.
- Specs and plans already hold the detail, so link to them; don't retell them.

## Approaches considered

1. **A separate `developers/` tree** (a review panel's pick): keeps the
   business folders clean, but splits one feature over two places. Not chosen.
2. **One folder per topic** (chosen, the owner's proposal): one place per
   feature, with the README as the way in for everyone.
3. **Several technical files per topic** (implementation, decisions,
   operations): more files that mostly repeat the specs. Not chosen.

## Builder's calls

- The technical file is one page, `technical.md`.
- A product has its own users, goal and way in. Topics used directly by people
  of two or more products, and services that serve several, go in `common`.
- A setting's full row lives in one place: the topic of the program that reads it.
- Every spec and plan link carries a state backed by evidence, or "Not checked".
- Ignored and encrypted config files are never opened.
- `wiki.yaml` becomes format 2, with a `written` counter and `by_hand` flags.
  They fix two bugs: the skill's own text was reported as hand edits, and
  hand edits were forgotten after one full update.
- Moving a format 1 wiki is its own run. It moves files and technical sections
  and changes link targets, also in `progress.md` and Team notes, never words.

## Non-goals

No scripts or dependencies, no code walkthroughs, no route or column lists, no
page per class or per module, no cross-repository wiki.
