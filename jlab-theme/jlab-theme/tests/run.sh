#!/usr/bin/env bash
# Visual smoke test: starts JupyterLab on a throw-away config dir with the theme installed, drives it
# through the real JupyterLab command API and writes screenshots to tests/out/.
#
#   cd jlab-theme/tests && npm install            # once (puppeteer-core + a bundled Chromium; or set CHROME_PATH)
#   ./run.sh                                       # default scenes
#   ./run.sh notebook,menu,settings,terminal2      # chosen scenes (see scenes.mjs)
#
# Run it from the project so `uv run` picks the project's JupyterLab.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/.." && pwd)"
SCENES="${1:-notebook,nb_code,nb_outputs,menu,palette,dialog,settings,terminal2,console,editor,mdfile,viewers,launcher,sidebars}"
RUN="${NTHX_RUN:-uv run}"                          # set NTHX_RUN="" to use the active environment
export JUPYTER_CONFIG_DIR="$HERE/.jcfg" JUPYTERLAB_SETTINGS_DIR="$HERE/.jcfg/user-settings" \
       JUPYTERLAB_WORKSPACES_DIR="$HERE/.jcfg/workspaces" JUPYTER_RUNTIME_DIR="$HERE/.jcfg/runtime" NTHX_PORT="${NTHX_PORT:-8899}"
mkdir -p "$HERE/fixtures" "$HERE/out"
( cd "$HERE" && $RUN python make_demo.py >/dev/null && cd fixtures && $RUN jupyter nbconvert --to notebook --execute --allow-errors --inplace demo.ipynb >/dev/null 2>&1 ) || true
$RUN python "$ROOT/nthx.py" install >/dev/null
( cd "$HERE/fixtures" && $RUN jupyter lab --no-browser --port "$NTHX_PORT" --IdentityProvider.token=nthx --ServerApp.root_dir="$HERE/fixtures" \
    --LabApp.expose_app_in_browser=True --allow-root > "$HERE/.jlab.log" 2>&1 & echo $! > "$HERE/.pid" )
trap 'kill $(cat "$HERE/.pid") 2>/dev/null || true' EXIT
for _ in $(seq 1 60); do curl -s -o /dev/null "http://localhost:$NTHX_PORT/lab?token=nthx" && break; sleep 1; done
cd "$HERE" && node scenes.mjs "$HERE/out" "$SCENES"
echo "screenshots in $HERE/out"
