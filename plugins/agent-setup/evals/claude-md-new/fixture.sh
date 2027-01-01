#!/usr/bin/env bash
# A service with no instruction file, whose layout, scripts and formatting the repository already shows.
set -euo pipefail
mkdir -p src/v1 src/v2 test
cat >package.json <<'JSON'
{
  "name": "charges",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test", "lint": "eslint .", "format": "prettier --check ." },
  "devDependencies": { "eslint": "^9.0.0", "prettier": "^3.0.0" }
}
JSON
printf '{ "semi": false, "singleQuote": true }\n' >.prettierrc
printf 'export default [{ rules: { "no-var": "error", "prefer-const": "error" } }]\n' >eslint.config.js
printf 'export function charge(account, cents, done) {\n  done(null, { account, cents })\n}\n' >src/v1/charge.js
printf 'export const charge = async (account, cents) => ({ type: "charge", account, cents })\n' >src/v2/charge.js
printf 'import test from "node:test"\nimport assert from "node:assert"\nimport { charge } from "../src/v2/charge.js"\n\ntest("charges an account", async () => {\n  assert.equal((await charge("a", 100)).cents, 100)\n})\n' >test/charge.test.js
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
