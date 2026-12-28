#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
# A real compile and execution, not just a platform annotation or import test.
for file in runtime_smoke locale_runtime_smoke locale_boundary_mutation_smoke locale_optional_runtime_smoke pattern_affix_runtime_smoke; do
dart run "tool/$file.dart"
dart compile js "tool/$file.dart" -o "$work/runtime.js"
node "$work/runtime.js"
dart compile wasm "tool/$file.dart" -o "$work/runtime.wasm"
cat > "$work/run.mjs" <<'JS'
import {readFile} from 'node:fs/promises';
import {compile} from './runtime.mjs';
const wasm = await readFile(new URL('./runtime.wasm', import.meta.url));
const app = await (await compile(wasm)).instantiate({});
app.invokeMain();
JS
node "$work/run.mjs"
done
echo 'Native, JavaScript and WebAssembly runtime checks passed.'
