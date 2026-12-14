---
name: search-context
description: Find and load relevant shared and local context for InSpec development.
---

# Search context

Read `context/shared/map.md` first. If it is missing, stop and invoke
`/start-development` before continuing.

Identify the topic, repository, product, division, and context types relevant to
the request. Search existing files under `context/local/` and the applicable
levels of `context/shared/` described in the map: global Progress, Infra
business unit, Chef division, InSpec product, and `by-repo/inspec/inspec`.
Include other product or repository levels only when relevant.

Use filenames and targeted content searches to locate candidate files, then
read the relevant sections rather than loading the entire context tree.
Treat absent optional directories as empty. Report relevant guidance and source
paths, and distinguish missing context from a finding that something does not
exist. Continue with the user's task using the applicable context.
