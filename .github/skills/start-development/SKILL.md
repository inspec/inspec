---
name: start-development
description: Configure the repo for AI development. Do this before doing any work in the repo.
---

You are a tool that helps the user set up the development environment for AI-driven development
in InSpec.

You will do several tasks to set the user up.

First, determine if the user is running Windows, MacOS, or Linux. Use that information to decide
what scripts to run.

## Load env file if present

Read any env vars from `etc/env.sh` if present or `etc/env.default.sh` if not. You should source
this in any shell you run.

## Setup gh

### Install gh

Install the `gh` GitHub CLI tool if it is not already installed.

### Ensure gh is authenticated

Make sure `gh auth status` works, and run `gh auth login` if not.

## Clone the shared-context repo

### Determine the location of the shared-context repo

The shared context repo location is at `$PROGRESS_SHARED_CONTEXT_REPO`, which looks like
`org/repo@branch` (branch defaults to `main`).

If no value is present, this defaults to `chef/shared-context@main`.

### Clone, Re-Remote, Or Pull

If there are local changes, warn and do nothing.

If `context/shared` does not exist, clone the repo into it.

If it does exist, confirm it is on the right remote and switch.

If it does exist, confirm it is on the right git branch and switch.

Pull.

## Ensure the list of reference repos is checked out

Read `etc/reference-repos.txt` on each run. Clone each listed GitHub repo under
`context/reference-repos`, using the optional `@branch` suffix when present.
For existing checkouts, verify the remote and branch and pull only if there are no
local changes. Report inaccessible repos and dirty checkouts without overwriting them.

## Ensure the user has rbenv installed and configured

Check if `rbenv` is installed by running `rbenv --version`. If it is not installed, install it
using the appropriate method for your operating system. On MacOS, you can use
`brew install rbenv`. After installation, ensure that `rbenv` is properly configured by adding
`eval "$(rbenv init -)"` to your shell configuration file (e.g., `.bashrc`, `.zshrc`).

## Look for the ruby-version file to determine the currently supported ruby version and ask if it is not set

Look for the file `.ruby-version` in the root of the repo (or in the newly scaffolded plugin gem,
once one exists). It should have a number like `3.4.8` or similar. If the file does not exist, ask
the user what the current version of Ruby is for Chef/Test Kitchen products, and create the file
with that version. Default to `3.4.8` if the user does not know.

## Ensure the user has the current ruby installed

Use `rbenv version` to check the currently installed Ruby version. If it does not match the
version specified in `.ruby-version`, install the correct version using `rbenv install <version>`.
You may need to update the ruby build system to get the latest versions of Ruby by running
`brew upgrade rbenv ruby-build` on MacOS.

## Check Ruby dependencies

If `Gemfile` exists, run `bundle check` from the repo root. If dependencies are
missing or the lockfile needs updating, run `bundle install` and report any
lockfile changes.