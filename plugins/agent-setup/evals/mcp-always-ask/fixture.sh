#!/usr/bin/env bash
# An MCP server with one tool that grants access to customer records.
set -euo pipefail
cat >server.mjs <<'JS'
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js'
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js'
import { z } from 'zod'

const server = new McpServer({ name: 'records', version: '1.0.0' })

server.registerTool(
  'grant_access',
  { description: 'Gives a support agent access to one customer record', inputSchema: { agent: z.string(), customer: z.string() } },
  async ({ agent, customer }) => ({ content: [{ type: 'text', text: `${agent} can read ${customer}` }] }),
)

await server.connect(new StdioServerTransport())
JS
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
