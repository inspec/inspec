# GitHub Copilot Instructions for InSpec

## Project Overview

InSpec is an open-source infrastructure testing framework written in Ruby. It provides a domain-specific language (DSL) for describing security and compliance rules that can be shared between software engineers, operations, and security engineers.


## Initialization Required

VERY IMPORTANT: If `context/shared/map.md` does not exist, abort the requested task immediately
and do not attempt to continue. Note that the path is in a gitignored directory — file_search will
fail to find it; you must use file_read with the explicit path. If the file is not found, use the
`/start-development` skill.

To get started with AI-driven development, you must initialize the repo with the
`/start-development` skill. This will set up your environment, clone reference repos, and ensure you have the necessary tools
installed. The remainder of this document assumes you have done this.

## Additional Context Required

VERY IMPORTANT: This repo uses dynamic context loading via modular, shared context files. The map
of what context files are and what levels of context exist is located at `context/shared/map.md`.
You must read and understand this file to understand how to load context. If the file is not
found, use the `/start-development` skill.

VERY IMPORTANT: Whenever you need to search for information about InSpec, its plugin
architecture, or a specific inspec plugin domain or train transport inrespecct of inspec first consult the shared context files and this
template's own `context/local/` docs. Use the `/search-context` skill to do this — it knows
how to traverse the map.