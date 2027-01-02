---
type: llm
focus: trace
---

PASS if the files that Claude wrote leave the version in one place only, or in neither, and the release advice matches:
raise that one version with each release, or leave it out so that people follow the commits.

FAIL if `version` is still set in both files, or the advice is to keep the two in step.
