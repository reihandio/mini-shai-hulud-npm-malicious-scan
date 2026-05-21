#!/usr/bin/env bash
# =============================================================================
# scan.sh — Check if your project depends on known-malicious npm packages
# Source list: packages flagged on 2026-05-19 (AntV ecosystem + others)
# Usage:  bash scan.sh [path/to/project]   (defaults to current directory)
# =============================================================================

set -euo pipefail

PROJECT_DIR="${1:-.}"
FOUND=0
CHECKED=0

RED='\033[0;31m'
YEL='\033[1;33m'
GRN='\033[0;32m'
CYN='\033[0;36m'
NC='\033[0m'

# -----------------------------------------------------------------------------
# Full list of affected npm packages (name only; version-agnostic check)
# -----------------------------------------------------------------------------
AFFECTED_PACKAGES=(
  # AntV core & renderers
  "@antv/g"
  "@antv/g-lite"
  "@antv/g-canvas"
  "@antv/g-svg"
  "@antv/g-webgl"
  "@antv/g-webgpu"
  "@antv/g-canvaskit"
  "@antv/g-mobile"
  "@antv/g-mobile-canvas"
  "@antv/g-mobile-svg"
  "@antv/g-mobile-webgl"
  "@antv/g-base"
  "@antv/g-compat"
  "@antv/g-perf"
  "@antv/g-math"
  "@antv/g-gesture"
  "@antv/g-lottie-player"
  "@antv/g-image-exporter"
  "@antv/g-camera-api"
  "@antv/g-css-layout-api"
  "@antv/g-css-typed-om-api"
  "@antv/g-dom-mutation-observer-api"
  "@antv/g-web-animations-api"
  "@antv/g-web-components"
  "@antv/g-components"
  "@antv/g-layout-blocklike"
  "@antv/g-pattern"
  "@antv/g-shader-components"
  "@antv/g-mobile-canvas-element"
  "@antv/g-device-api"

  # AntV G plugins
  "@antv/g-plugin-canvas-renderer"
  "@antv/g-plugin-canvas-picker"
  "@antv/g-plugin-canvas-path-generator"
  "@antv/g-plugin-svg-renderer"
  "@antv/g-plugin-svg-picker"
  "@antv/g-plugin-webgl-renderer"
  "@antv/g-plugin-webgl-device"
  "@antv/g-plugin-webgpu-device"
  "@antv/g-plugin-device-renderer"
  "@antv/g-plugin-canvaskit-renderer"
  "@antv/g-plugin-html-renderer"
  "@antv/g-plugin-image-loader"
  "@antv/g-plugin-dom-interaction"
  "@antv/g-plugin-dragndrop"
  "@antv/g-plugin-gesture"
  "@antv/g-plugin-control"
  "@antv/g-plugin-3d"
  "@antv/g-plugin-annotation"
  "@antv/g-plugin-a11y"
  "@antv/g-plugin-rough-canvas-renderer"
  "@antv/g-plugin-rough-svg-renderer"
  "@antv/g-plugin-zdog-canvas-renderer"
  "@antv/g-plugin-zdog-svg-renderer"
  "@antv/g-plugin-box2d"
  "@antv/g-plugin-matterjs"
  "@antv/g-plugin-physx"
  "@antv/g-plugin-gpgpu"
  "@antv/g-plugin-yoga"
  "@antv/g-plugin-css-select"
  "@antv/g-plugin-mobile-interaction"

  # AntV WebGPU / WebGL compute
  "@antv/g-webgpu-compiler"
  "@antv/g-webgpu-core"
  "@antv/g-webgpu-engine"
  "@antv/g-webgpu-unitchart"
  "@antv/g-webgpu-raytracer"
  "@antv/g-webgl-compute"
  "@antv/webgpu-graph"
  "@antv/layout-gpu"
  "@antv/layout-wasm"
  "@antv/gl-matrix"

  # React/Vue/Angular wrappers for G
  "@antv/react-g"
  "@antv/f-react"
  "@antv/f-vue"
  "@antv/f-my"
  "@antv/f-wx"
  "@antv/f-lottie"
  "@antv/f-engine"
  "@antv/f-test-utils"
  "@antv/f-charts"

  # G2 / G2Plot
  "@antv/g2"
  "@antv/g2plot"
  "@antv/g2plot-schemas"
  "@antv/g2-plugin-slider"
  "@antv/g2-brush"
  "@antv/g2-ssr"
  "@antv/g2-extension-3d"
  "@antv/g2-extension-ava"
  "@antv/g2-extension-plot"

  # G6 graph
  "@antv/g6"
  "@antv/g6-core"
  "@antv/g6-pc"
  "@antv/g6-element"
  "@antv/g6-plugin"
  "@antv/g6-plugins"
  "@antv/g6-ssr"
  "@antv/g6-cli"
  "@antv/g6-mobile"
  "@antv/g6-wx"
  "@antv/g6-alipay"
  "@antv/g6-extension-react"
  "@antv/g6-extension-3d"
  "@antv/g6-react-node"
  "@antv/g6-editor"
  "@antv/g6-plugin-map-view"

  # F2 mobile chart
  "@antv/f2"
  "@antv/f2-react"
  "@antv/f2-vue"
  "@antv/f2-wx"
  "@antv/f2-my"
  "@antv/f2-site"
  "@antv/f2-canvas"
  "@antv/f2-graphic"
  "@antv/f2-wordcloud"
  "@antv/f2-algorithm"
  "@antv/f2-context"
  "@antv/f-engine"
  "@antv/my-f2"
  "@antv/my-f2-pc"
  "@antv/wx-f2"
  "@antv/f2-graphic"

  # F6
  "@antv/f6"
  "@antv/f6-core"
  "@antv/f6-element"
  "@antv/f6-plugin"
  "@antv/f6-wx"
  "@antv/f6-alipay"
  "@antv/f6-hammerjs"
  "@antv/f6-ui"

  # S2 (spreadsheet)
  "@antv/s2"
  "@antv/s2-react"
  "@antv/s2-vue"
  "@antv/s2-react-components"
  "@antv/s2-ssr"

  # L7 geo/map
  "@antv/l7"
  "@antv/l7-core"
  "@antv/l7-layers"
  "@antv/l7-renderer"
  "@antv/l7-source"
  "@antv/l7-scene"
  "@antv/l7-component"
  "@antv/l7-map"
  "@antv/l7-maps"
  "@antv/l7-utils"
  "@antv/l7-draw"
  "@antv/l7-three"
  "@antv/l7-react"
  "@antv/l7-editor"
  "@antv/l7-mini"
  "@antv/l7-district"
  "@antv/l7-leaflet"
  "@antv/l7-mapkit"
  "@antv/l7-pass"
  "@antv/l7-composite-layers"
  "@antv/l7-extension-g-layer"
  "@antv/l7plot"
  "@antv/l7plot-component"
  "@antv/larkmap"

  # X6 diagram
  "@antv/x6"
  "@antv/x6-common"
  "@antv/x6-geometry"
  "@antv/x6-vector"
  "@antv/x6-react"
  "@antv/x6-react-shape"
  "@antv/x6-react-components"
  "@antv/x6-vue-shape"
  "@antv/x6-vue3-shape"
  "@antv/x6-angular-shape"
  "@antv/x6-components"
  "@antv/x6-plugin-stencil"
  "@antv/x6-plugin-dnd"
  "@antv/x6-plugin-selection"
  "@antv/x6-plugin-keyboard"
  "@antv/x6-plugin-clipboard"
  "@antv/x6-plugin-history"
  "@antv/x6-plugin-export"
  "@antv/x6-plugin-transform"
  "@antv/x6-plugin-snapline"
  "@antv/x6-plugin-scroller"
  "@antv/x6-plugin-minimap"

  # XFlow
  "@antv/xflow"
  "@antv/xflow-core"
  "@antv/xflow-extension"
  "@antv/xflow-hook"
  "@antv/xflow-diff"

  # Graphin
  "@antv/graphin"
  "@antv/graphin-components"
  "@antv/graphin-icons"
  "@antv/graphin-graphscope"

  # AVA / data analysis
  "@antv/ava"
  "@antv/ava-react"
  "@antv/lite-insight"
  "@antv/insight-component"
  "@antv/narrative-text-editor"
  "@antv/narrative-text-schema"
  "@antv/narrative-text-vis"
  "@antv/thumbnails"
  "@antv/thumbnails-component"
  "@antv/word-scale-chart"
  "@antv/chart-linter"
  "@antv/chart-visualization-skills"
  "@antv/chart-node-g6"
  "@antv/gpt-vis"
  "@antv/gpt-vis-ssr"
  "@antv/infographic"
  "@antv/data-wizard"
  "@antv/dw-analyzer"
  "@antv/dw-transform"
  "@antv/dw-random"
  "@antv/dw-util"
  "@antv/ckb"
  "@antv/data-set"
  "@antv/data-samples"
  "@antv/vis-predict-engine"

  # GI (graph intelligence)
  "@antv/gi-sdk"
  "@antv/gi-sdk-app"
  "@antv/gi-cli"
  "@antv/gi-assets-basic"
  "@antv/gi-assets-advance"
  "@antv/gi-assets-algorithm"
  "@antv/gi-assets-scene"
  "@antv/gi-assets-xlab"
  "@antv/gi-assets-graphscope"
  "@antv/gi-assets-tugraph"
  "@antv/gi-assets-tugraph-analytics"
  "@antv/gi-assets-janusgraph"
  "@antv/gi-assets-neo4j"
  "@antv/gi-assets-hugegraph"
  "@antv/gi-assets-galaxybase"
  "@antv/gi-common-components"
  "@antv/gi-theme-antd"
  "@antv/gi-mock-data"
  "@antv/gi-public-data"

  # LI (location intelligence)
  "@antv/li-sdk"
  "@antv/li-editor"
  "@antv/li-core-assets"
  "@antv/li-analysis-assets"
  "@antv/li-aiearth-assets"
  "@antv/li-sam-assets"
  "@antv/li-p2"

  # Dipper
  "@antv/dipper-map"
  "@antv/dipper-component"
  "@antv/dipper-hooks"

  # Misc AntV utils
  "@antv/util"
  "@antv/attr"
  "@antv/adjust"
  "@antv/coord"
  "@antv/scale"
  "@antv/component"
  "@antv/algorithm"
  "@antv/hierarchy"
  "@antv/matrix-util"
  "@antv/path-util"
  "@antv/dom-util"
  "@antv/color-util"
  "@antv/color-schema"
  "@antv/smart-color"
  "@antv/geo-coord"
  "@antv/event-emitter"
  "@antv/async-hook"
  "@antv/d3-color"
  "@antv/d3-interpolate"
  "@antv/gl-matrix"
  "@antv/graphlib"
  "@antv/layout-gpu"
  "@antv/layout-wasm"
  "@antv/sam"
  "@antv/t8"
  "@antv/a8"
  "@antv/torch"
  "@antv/stat"
  "@antv/expr"
  "@antv/interaction"
  "@antv/translator"
  "@antv/knowledge"
  "@antv/awards"
  "@antv/istanbul"
  "@antv/github-config-cli"
  "@antv/semantic-release-pnpm"
  "@antv/gatsby-theme"
  "@antv/dumi-theme-antv"
  "@antv/vendor"
  "@antv/mcp-server-antv"
  "@antv/mcp-server-chart"

  # Standalone packages (same release batch)
  "timeago.js"
  "timeago-react"
  "ribbon.js"
  "slice.js"
  "canvas-nest.js"
  "size-sensor"
  "word-width"
  "uri-parse"
  "fixed-round"
  "filesize.js"
  "onfire.js"
  "miz"
  "xmorse"
  "amapcn"
  "ai-figure"
  "relationship.js"
  "boring-avatars-vanilla"
  "echarts-for-react"
  "gantt-for-react"
  "react-adsense"
  "byte-parser"
  "mcp-echarts"
  "mcp-mermaid"
  "ast-plugin"
  "lint-md"
  "lint-md-cli"
  "jest-canvas-mock"
  "jest-electron"
  "jest-url-loader"
  "jest-less-loader"
  "jest-random-mock"
  "jest-date-mock"
  "jest-expect"
  "babel-plugin-version"
  "@lint-md/core"
  "@lint-md/cli"
  "@lint-md/parser"
  "@antv/g6-react-node"
  "@antv/f2-my"
)

# -----------------------------------------------------------------------------
# Helper: check if a package exists in node_modules or package.json/lock files
# -----------------------------------------------------------------------------
check_package() {
  local pkg="$1"
  local found_in=""

  # 1. node_modules directory
  local mod_path="${PROJECT_DIR}/node_modules/${pkg}"
  if [[ -d "$mod_path" ]]; then
    found_in="node_modules"
  fi

  # 2. package.json (dependencies / devDependencies / peerDependencies)
  local pkgjson="${PROJECT_DIR}/package.json"
  if [[ -f "$pkgjson" ]]; then
    # Escape @ and / for grep
    local escaped
    escaped=$(printf '%s' "$pkg" | sed 's/[@\/]/\\&/g')
    if grep -q "\"${escaped}\"" "$pkgjson" 2>/dev/null; then
      found_in="${found_in:+$found_in, }package.json"
    fi
  fi

  # 3. package-lock.json
  local lockjson="${PROJECT_DIR}/package-lock.json"
  if [[ -f "$lockjson" ]]; then
    local escaped
    escaped=$(printf '%s' "$pkg" | sed 's/[@\/]/\\&/g')
    if grep -q "\"${escaped}\"" "$lockjson" 2>/dev/null; then
      found_in="${found_in:+$found_in, }package-lock.json"
    fi
  fi

  # 4. yarn.lock
  local yarnlock="${PROJECT_DIR}/yarn.lock"
  if [[ -f "$yarnlock" ]]; then
    if grep -qF "\"${pkg}" "$yarnlock" 2>/dev/null || grep -qF "${pkg}@" "$yarnlock" 2>/dev/null; then
      found_in="${found_in:+$found_in, }yarn.lock"
    fi
  fi

  # 5. pnpm-lock.yaml
  local pnpmlock="${PROJECT_DIR}/pnpm-lock.yaml"
  if [[ -f "$pnpmlock" ]]; then
    local escaped
    escaped=$(printf '%s' "$pkg" | sed 's/[@\/]/\\&/g')
    if grep -q "${escaped}" "$pnpmlock" 2>/dev/null; then
      found_in="${found_in:+$found_in, }pnpm-lock.yaml"
    fi
  fi

  if [[ -n "$found_in" ]]; then
    echo -e "  ${RED}[FOUND]${NC} ${YEL}${pkg}${NC}  →  ${found_in}"
    FOUND=$((FOUND + 1))
  fi
  CHECKED=$((CHECKED + 1))
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------
echo ""
echo -e "${CYN}========================================================${NC}"
echo -e "${CYN}  npm Malicious Package Scanner${NC}"
echo -e "${CYN}  Project: ${PROJECT_DIR}${NC}"
echo -e "${CYN}  Date:    $(date -u '+%Y-%m-%d %H:%M:%S UTC')${NC}"
echo -e "${CYN}========================================================${NC}"
echo ""

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo -e "${RED}ERROR: Directory not found: ${PROJECT_DIR}${NC}"
  exit 1
fi

# Warn if no manifest files detected
if [[ ! -f "${PROJECT_DIR}/package.json" && \
      ! -f "${PROJECT_DIR}/package-lock.json" && \
      ! -f "${PROJECT_DIR}/yarn.lock" && \
      ! -f "${PROJECT_DIR}/pnpm-lock.yaml" && \
      ! -d "${PROJECT_DIR}/node_modules" ]]; then
  echo -e "${YEL}WARNING: No package.json, lock files, or node_modules found.${NC}"
  echo -e "${YEL}         Results may be incomplete.${NC}"
  echo ""
fi

echo -e "Scanning ${#AFFECTED_PACKAGES[@]} known-malicious packages...\n"

for pkg in "${AFFECTED_PACKAGES[@]}"; do
  check_package "$pkg"
done

echo ""
echo -e "${CYN}========================================================${NC}"
echo -e "  Packages checked : ${CHECKED}"

if [[ $FOUND -gt 0 ]]; then
  echo -e "  ${RED}Matches found    : ${FOUND}${NC}"
  echo ""
  echo -e "${RED}  ⚠  ACTION REQUIRED:${NC}"
  echo -e "     1. Remove or replace the packages listed above."
  echo -e "     2. Run:  npm install  (or yarn/pnpm equivalent)"
  echo -e "     3. Audit your lock file for transitive dependencies:"
  echo -e "        npm ls <package-name>"
  echo -e "     4. Consider running:  npm audit"
  echo -e "     5. If a CI/CD pipeline ran with these packages,"
  echo -e "        rotate any secrets/tokens that were in scope."
else
  echo -e "  ${GRN}Matches found    : 0  —  No affected packages detected.${NC}"
fi

echo -e "${CYN}========================================================${NC}"
echo ""

exit $( [[ $FOUND -gt 0 ]] && echo 1 || echo 0 )
