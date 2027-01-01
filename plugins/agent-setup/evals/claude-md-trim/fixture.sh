#!/usr/bin/env bash
# A shop whose CLAUDE.md mixes two facts the code can't show with a layout, style rules a linter enforces, rules for one
# folder, a release procedure and a prohibition that has to hold every time.
set -euo pipefail
mkdir -p src/api src/emails db/migrations
cat >package.json <<'JSON'
{
  "name": "shop",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test", "lint": "eslint ." },
  "devDependencies": { "eslint": "^9.0.0" }
}
JSON
printf 'export default [{ rules: { "no-var": "error", "prefer-const": "error", eqeqeq: "error" } }]\n' >eslint.config.js
printf 'export const order = (id) => ({ id })\n' >src/api/order.js
printf '<table role="presentation"><tr><td>Thanks for your order</td></tr></table>\n' >src/emails/receipt.html
printf 'create table orders (id text primary key);\n' >db/migrations/0001_orders.sql
cat >CLAUDE.md <<'MD'
# shop

This is a Node.js service for an online shop.

## Structure

- `src/api/` holds the API handlers.
- `src/emails/` holds the email templates.
- `db/migrations/` holds the database migrations.
- `package.json` holds the scripts and dependencies.

## Code style

- IMPORTANT: Never use `var`.
- Use `const` unless a variable is reassigned.
- ALWAYS use `===`, never `==`.
- Write clean, readable code.

## Emails

- Lay templates out with tables: Outlook ignores flexbox and grid.
- Keep each template under 102 KB, because Gmail clips a longer one and hides the unsubscribe link.
- Write every style inline.

## Payments

- The payment provider retries a webhook for three days, so a handler has to accept the same event twice.

## Releasing

1. Update the version in `package.json`.
2. Run `npm test` and `npm run lint`.
3. Add the changes to the shared release calendar.
4. Tag the commit `shop-v<version>` and push the tag.
5. Watch the deploy channel for ten minutes, and roll back with the previous tag if the error rate rises.

## Database

- VERY IMPORTANT: NEVER edit a migration that is already in `db/migrations/`. The deploy stops when a checksum changes.
MD
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
