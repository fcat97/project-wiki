# Deployed versions

`docs/deployments.yaml` says which version of each deployable unit was last released, and
where. The release step writes it, so it stays right without anyone remembering. It records
releases; it doesn't check that anything is running.

It is not part of the wiki: it works without one, and a change to it never makes a wiki out of
date.

## Format

```yaml
format: 1
deployments:                      # one entry per unit and environment
  - unit: order-service           # a slug; never changes
    title: "Order service"
    covers: [svc.order]
    environment: production       # one word, such as production or staging
    version: "2.4.1"
    commit: <full 40-char SHA that was deployed>
    date: 2026-12-30
    url: https://example.com      # optional
```

- Every key but `url` is required. A new release **replaces** the entry with the same `unit`
  and `environment`. Older releases are in the file's git history.
- **`covers`** lists what the unit contains: topic IDs from `wiki.yaml`, `product:<id>` for
  everything in a product (`product:common` too), or `project` for the whole repository. Without
  a wiki, use `[project]`.
- Never write secrets, private addresses or internal host names.

## From a release script

Copy this into the script, and call it only after the deploy succeeded. Then commit the file.

```sh
# record_deployment <unit> <title> <covers> <environment> <version> [<url>]
# Run from the repository root, only after the deploy succeeded.
record_deployment() (
  [ $# -ge 5 ] || { echo "record_deployment: needs 5 arguments" >&2; exit 1; }
  case "$*" in *[\"\\]*) echo "record_deployment: no quotes or backslashes" >&2; exit 1;; esac
  case "$1$4" in *[[:space:]]*) echo "record_deployment: no spaces in unit or environment" >&2; exit 1;; esac
  f=docs/deployments.yaml
  sha=$(git rev-parse HEAD) || exit 1
  mkdir -p docs
  [ -f "$f" ] || printf 'format: 1\ndeployments:\n' > "$f"
  awk -v u="$1" -v e="$4" '
    function flush() { if (block != "" && !(unit == u && env == e)) printf "%s", block; block = "" }
    /^  - unit: / { flush(); unit = $3; env = ""; block = $0 "\n"; next }
    block != "" && /^    / { if ($1 == "environment:") env = $2; block = block $0 "\n"; next }
    { flush(); print }
    END { flush() }' "$f" > "$f.new" || exit 1
  printf '  - unit: %s\n    title: "%s"\n    covers: [%s]\n    environment: %s\n    version: "%s"\n    commit: %s\n    date: %s\n' \
    "$1" "$2" "$3" "$4" "$5" "$sha" "$(date +%F)" >> "$f.new"
  [ -z "${6:-}" ] || printf '    url: %s\n' "$6" >> "$f.new"
  mv "$f.new" "$f"
)
```

## Record the deployment

For a release made by hand, when the user says "record the deployment":

1. Find the unit, environment, version and deployed commit in the conversation, the tags and
   the file's existing entries. **Ask for anything you can't find. Never guess**, and don't assume
   the deployed commit is `HEAD`.
2. Show the entry, and the one it replaces, and **wait for approval**.
3. Write it to `docs/deployments.yaml`, creating the file if needed. Touch nothing else: the
   checks in `before-writing.md` don't apply, and `written` in `wiki.yaml` stays as it is.
4. Don't commit. Suggest `chore: record <unit> <version> deployment`.
