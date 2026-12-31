# Libraries packed into overlook.html

Unmodified release files, so the page works offline with nothing to install. All are MIT licensed.

| File | Library | Version | SHA-256 of the released file |
|---|---|---|---|
| `markdown-it.min.js` | [markdown-it](https://github.com/markdown-it/markdown-it) | 14.1.0 | `38c70a1e7ca91ab40e2d9e6e60129851a717ed1c7d4acbbdd41bf9503791cf68` |
| `js-yaml.min.js` | [js-yaml](https://github.com/nodeca/js-yaml) | 4.1.0 | `45dc3dd03dc07a06705a2c2989b8c7f709013f04bd5386e3279d4e447f07ebd7` |
| `mermaid.min.js.gz.b64` | [mermaid](https://github.com/mermaid-js/mermaid) | 11.12.0 | `07e37dfa97b337ccc85365d57eddf99b9706f09db3b59b260d0333b23b343c4b` |

mermaid is stored compressed: `gzip -9n | base64 -w 120`. The page unpacks it only when it
shows a diagram.
