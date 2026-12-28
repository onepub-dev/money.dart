#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# Native Linux localeName reads process environment. Clear overriding LC*
# variables, then prove specific success, special C, and unknown locale.
env -u LC_ALL -u LC_CTYPE -u LANGUAGE LANG=en_AU.UTF-8 \
  dart run -Dmoney2.nativeSystemSmoke=en-AU tool/system_locale_runtime_smoke.dart
env -u LC_ALL -u LC_CTYPE -u LANGUAGE LANG=C \
  dart run tool/system_locale_runtime_smoke.dart
env -u LC_ALL -u LC_CTYPE -u LANGUAGE LANG=zz_ZZ.UTF-8 \
  dart run tool/system_locale_runtime_smoke.dart

dart compile js -Dmoney2.webSystemSmoke=true \
  tool/system_locale_runtime_smoke.dart -o "$work/runtime.js"
dart compile wasm -Dmoney2.webSystemSmoke=true \
  tool/system_locale_runtime_smoke.dart -o "$work/runtime.wasm"
cat > "$work/navigator.cjs" <<'JS'
// The Dart JS runtime also reads navigator.userAgent at initialization.
// Count only navigator.language accesses for the scripted sequence.
const sources = [
  () => 'en-AU',
  () => 'de-DE',
  () => undefined,
  () => { throw new Error('navigator.language unavailable'); },
  () => 'en--US',
  () => 'zz-ZZ',
  () => 'ar-LB-u-nu-latn',
];
let reads = 0;
Object.defineProperty(globalThis, 'navigator', {
  configurable: true,
  value: {
    get language() {
      if (reads >= sources.length) throw new Error('Extra locale read');
      return sources[reads++]();
    }
  }
});
module.exports = () => {
  if (reads !== sources.length) throw new Error('Missing locale reads');
};
JS
cat > "$work/run.cjs" <<'JS'
const check = require('./navigator.cjs');
require('./runtime.js');
check();
JS
cat > "$work/run.mjs" <<'JS'
import check from './navigator.cjs';
import {readFile} from 'node:fs/promises';
import {compile} from './runtime.mjs';
const wasm = await readFile(new URL('./runtime.wasm', import.meta.url));
const app = await (await compile(wasm)).instantiate({});
app.invokeMain();
check();
JS
node "$work/run.cjs"
node "$work/run.mjs"
# Compile the fallback-only path, then run with no navigator at all.
dart compile js tool/system_locale_runtime_smoke.dart -o "$work/missing.js"
dart compile wasm tool/system_locale_runtime_smoke.dart -o "$work/missing.wasm"
cat > "$work/missing.cjs" <<'JS'
delete globalThis.navigator;
require('./missing.js');
JS
cat > "$work/missing-run.mjs" <<'JS'
import {readFile} from 'node:fs/promises';
import {compile} from './missing.mjs';
delete globalThis.navigator;
const wasm = await readFile(new URL('./missing.wasm', import.meta.url));
const app = await (await compile(wasm)).instantiate({});
app.invokeMain();
JS
node "$work/missing.cjs"
node "$work/missing-run.mjs"
echo 'Native and scripted browser JS/WASM system-locale checks passed.'
