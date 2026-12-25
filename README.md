# Sakura Springs

A ninja adventure that runs in the browser: https://mitchell-1103.github.io/sakura-springs/

- `game/` is the game itself, ready to run from any web server.
- `status.json` feeds the game's status light. `working` is true while changes are being made, and `at` is when the game last changed.
- `tools/publish.sh` puts a new version live.
- `tools/build.mjs` prepares the site. Every push to `main` that changes the game publishes it.
