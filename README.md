# Echoes of Shinora

A 3D ninja adventure that runs in the browser: https://mitchell-1103.github.io/sakura-springs/

- `game/` is the finished game, ready to run from any web server. Every push to `main` that changes it publishes it, exactly as it is.
- `game/status.json` feeds the game's status light: `build` is the newest version, and `working` is true while changes are being made.
- `tools/publish.sh` puts a new version live. The files of the version before it stay for one release, so a tab that is still open can finish loading.
