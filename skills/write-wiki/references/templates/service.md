# <Service name> `svc.<service>`

*Content last changed at commit `<short sha>` (committed <YYYY-MM-DD>). Checked against the commit on the [home page](<relative link to README.md>).*

<2–4 sentences: what this service is responsible for in business terms, who
or what depends on it, and its most important limit.>

## What it is responsible for `svc.<service>.responsibility`

<The business capabilities it owns, as a short list. Say what it does NOT
own when that's a common confusion.>

## Features it takes part in `svc.<service>.features`

- [<Feature name>](<relative link>): <its role in that feature>

## What it calls `svc.<service>.calls`

<!-- optional: omit if empty -->

| Calls | How | Why |
|---|---|---|
| <service or external system> | <sync request / event / queue / shared data> | <what it needs, in business terms> |

## What calls it `svc.<service>.called-by`

<!-- optional: omit if empty -->

| Caller | How | Why |
|---|---|---|
| <service, app or external system> | <sync request / event / queue> | <what it asks for> |

## External dependencies `svc.<service>.dependencies`

<!-- optional: omit if empty -->

- <Database, payment provider, email service, …>: <what it's used for>

## Where it lives `svc.<service>.where`

- `<folder or main class>`: <one sentence on its role>
