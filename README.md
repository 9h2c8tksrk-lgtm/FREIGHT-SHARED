# Freight Shared

A shared freight board for trucks running between sites: load a truck at one site, check items off (received / short / damaged) at the other, and message about each load.

- `index.html` — the whole app (single page, no build step).
- Live data comes from the Claude artifact runtime (`claude.use('db')`, `claude.use('user')`). Opened outside Claude, the page renders but shows "Open this board in Claude, signed in, to see live trucks" and cannot save.
- Live version: https://claude.ai/artifact/4tS6SWKS3ff5iY2TUnMbiq
