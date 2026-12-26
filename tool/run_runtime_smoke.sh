#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
# A real compile and execution, not just a platform annotation or import test.
dart run tool/runtime_smoke.dart
dart compile js tool/runtime_smoke.dart -o "$work/runtime.js"
node "$work/runtime.js"
dart compile wasm tool/runtime_smoke.dart -o "$work/runtime.wasm"
cat > "$work/run.mjs" <<'JS'
import {readFile} from 'node:fs/promises';
import {compile} from './runtime.mjs';
const wasm = await readFile(new URL('./runtime.wasm', import.meta.url));
const app = await (await compile(wasm)).instantiate({});
app.invokeMain();
JS
node "$work/run.mjs"
echo 'Native, JavaScript and WebAssembly runtime checks passed.'
