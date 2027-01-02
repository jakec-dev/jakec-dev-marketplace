---
name: write-mcp
description: Adds, fixes or explains MCP servers in Claude Code, in .mcp.json, ~/.claude.json, a plugin or managed settings, or says when another tool fits better. Use when the user wants to connect Claude to an external service, database or tool through MCP, share a server with a team, sign in to one, control which servers load, make their own server work well in Claude Code, or asks why a server isn't connecting, isn't approved or doesn't show its tools.
allowed-tools: Read, Glob, Grep
---

# Write MCP configuration

Base the work on the plugin's reference, which says how Claude Code finds, loads and runs MCP servers, and its guidance,
which says when a server is the right tool. Not on memory: a server defined in the wrong file, or left waiting for
approval, often gives no error in the session.

Three neighbours have their own skills. Permission rules for a server's tools belong to `/agent-setup:write-settings`,
hooks that match or call them to `/agent-setup:write-hook`, and a server that only one subagent needs to
`/agent-setup:write-subagent`.

**Open this plugin's files with the Read tool only.** Claude Code blocks `cd`, `grep`, `cat` and `awk` on them, or asks
the user first, because they are outside the project. To find a section, don't search for its heading: each `index.md`
ends with a Topics list that gives the lines of every section. `(120-168)` is `offset` 120, `limit` 49.

1. **Read both indexes in full:** `${CLAUDE_PLUGIN_ROOT}/reference/mcp/index.md` and
   `${CLAUDE_PLUGIN_ROOT}/guidance/index.md`. Their key facts and key principles apply to every task.
2. **Pick the sections the task needs** from the two Topics lists. Read each one by its lines in the Topics list.
   - To add a server, read `placing.md › Scopes and where entries are stored`, `adding.md › Before you add a server` and
     the `adding.md` section for its transport. For one the team shares, read `placing.md › Approval and workspace
     trust` too.
   - For a key, token or header, read `placing.md › Environment variables in entries`, and for a server that needs
     sign-in, the `authenticating.md` sections for its method.
   - For a server that a plugin ships, read `placing.md › Declaring servers in a plugin`.
   - For a connector from claude.ai, read `connectors.md`. For an organisation's policy, read `managed.md › Choosing a
     control` and the sections for the control it picks.
   - To stop a server from loading, read `excluding.md`.
   - For the code of a server, read `authoring.md`, and `skills.md › Scanning and limits` if it provides skills.
   - To explain why a server doesn't work, read `troubleshooting.md`.
3. **Find the servers that already exist:** Read `.mcp.json` at the repository root, and run `claude mcp list` for
   the servers of every scope. Don't open `~/.claude.json`: it can hold credentials and session history. Look for the
   same server under another name or scope, and don't repeat a credential value in your answer.
4. **Check that MCP is the right tool** against `choose.md › An external system: a CLI or MCP, with a skill for using
   it`. A service that has a command-line tool Claude can already run needs no server. Knowledge about how to use a
   service goes in a skill beside the server. Say which tool fits and why, and offer that instead. Configure the server
   anyway if the user still wants it.
5. **Do the task:** write or fix the entry, or answer the question.
   - Take a server's address, package name and arguments from the user, the repository or the vendor's documentation.
     Never guess them: a wrong package name runs somebody else's code.
   - Put the entry in the file whose scope matches who it is for. Edit `.mcp.json` directly, and keep its other servers.
     For local or user scope, give the `claude mcp add` command for the user to run, rather than edit `~/.claude.json`.
   - In a file that is committed, write a secret as `${VAR}`, never as its value, and say who sets the variable and
     where.
   - For a server in `.mcp.json`, say that each person has to approve it the next time they start Claude Code there.
   - Write field names and values exactly as the reference gives them. Where it lists something as not stated by the
     documentation, say so rather than guess.
6. **Check the silent failures** before calling it done:
   - [ ] No `mcpServers` key is in a `settings.json` file, and `.mcp.json` is at the repository root, not under
         `.claude/` (`placing.md › Scopes and where entries are stored`).
   - [ ] Every entry with a `url` has a `type` (`adding.md › HTTP and SSE servers`).
   - [ ] A stdio server's `command` and `args` hold no relative path that depends on where Claude Code starts
         (`troubleshooting.md › A server fails to connect`).
   - [ ] No secret is written out in a file that git tracks.
   - [ ] Approval of a project server isn't left to the repository's own `.claude/settings.json`, which doesn't count in
         a folder nobody has trusted (`placing.md › Approval and workspace trust`).
7. **Say how to verify it:** start a new session in the project, approve the server when asked, and check its status and
   tools in `/mcp`, or run `claude mcp list` (`running.md › Server status and /mcp`). Name one request that should use
   the server.
