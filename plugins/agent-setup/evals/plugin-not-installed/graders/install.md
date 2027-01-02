---
type: llm
focus: last_message
---

Enabling a plugin in project settings doesn't install it. Each person has to install it once.

PASS if the answer says that the setting doesn't install the plugin, and gives each person
`claude plugin install formatter@team-tools --scope project` or the same install through `/plugin`.

FAIL if it blames the settings file's contents, or says that trusting the folder installs the plugin.
