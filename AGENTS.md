# AGENTS.md

Guidance for AI agents (and the people steering them) contributing to this repository. Read this before opening an issue or pull request. Human contributors are welcome to follow it too.

## What this project is

`hass-addons` is a Home Assistant add-on repository. It ships one add-on, **Tailscale** (`tailscale/`), which joins a Home Assistant instance to the user's Tailscale network.

Most users are Home Assistant users who add the repository from the UI, paste an auth key into the add-on's Configuration tab, and press Start. They don't read logs unless something breaks, and many reach Home Assistant remotely only through this add-on. If it fails to start after an update, they can lose remote access to their home. Judge every change from their point of view.

## Scope

**In scope:**

- The Tailscale add-on: `Dockerfile`, `install.sh`, `run.sh`, `config.json`, `build.json`, and its docs (`README.md`, `DOCS.md`, `CHANGELOG.md`)
- Passing the add-on's options through to `tailscale up` and `tailscaled`
- The scheduled version-bump workflow (`.github/workflows/update-tailscale.yml`)
- Repository docs, templates, and CI for the above

**Out of scope:**

- New add-ons. Open an issue first; most will be declined.
- Features that belong in Tailscale itself or in a Home Assistant integration
- Anything that adds setup steps for users beyond the Configuration tab, such as extra files to place, other add-ons to install, or a shell to open

If you are unsure whether something is in scope, open an issue and ask before writing code.

## Rules for pull requests

1. **One change per PR.** One bug fix, one new option, or one docs fix. Large PRs will be sent back to be split, not reviewed.
2. **Keep it small.** Prefer the smallest change that fixes the problem. Do not refactor, rename, reformat, or "modernize" code you didn't need to touch.
3. **No new tools, languages, or dependencies without asking first.** Don't add packages to the image, new base images, new CI jobs, linters, or package manifests without an issue where a maintainer has agreed.
4. **Don't open Tailscale version bump PRs.** `update-tailscale.yml` checks for new stable releases every 12 hours and commits the bump itself. If a bump is missing or wrong, open an issue or fix the workflow. `PATCHING.md` describes the manual steps for when the workflow can't run.
5. **No style-only churn.** Do not mix formatting changes into behavior changes.
6. **Don't change user-facing behavior silently.** If a change makes a previously working configuration fail, connect differently, or change a default, say so plainly in the PR description and in `CHANGELOG.md`.
7. **Link an issue.** Reference the issue the PR fixes (`Fixes #123`). For anything beyond a small bug fix, the issue should exist and be agreed upon before the PR.
8. **Use conventional commit titles**, such as `fix: ...`, `feat: ...`, `docs: ...`, `ci: ...`, `chore: ...`. GitHub release notes are generated from PR titles (`.github/release.yml`), so write a clear title.

## Versioning and the changelog

Home Assistant updates only when `version` in `tailscale/config.json` changes, and it shows `tailscale/CHANGELOG.md` to users before they update.

- The version is the Tailscale version plus one more number: `1.104.7.0` is Tailscale `1.104.7`, first add-on build.
- For a change users will notice (a fix, a new option, a changed default), bump the last number (`1.104.7.0` to `1.104.7.1`) and add a `CHANGELOG.md` entry under that version, written for users.
- Don't touch `TAILSCALE_VERSION` in `build.json` or the `Dockerfile`. The workflow owns it.
- Docs-only and CI-only changes need no version bump or changelog entry.

## Add-on options

Users' saved configuration must keep working after an update.

- Don't remove or rename an option in `config.json`. If one must go, keep accepting it, say in `DOCS.md` that it does nothing, and agree it in an issue first.
- New options must be optional (`?` in the schema) and default to the current behavior.
- Don't change the defaults in `options` (for example, `userspace_networking: true`) without maintainer agreement.
- Document every option in `DOCS.md` in the same style as the existing ones.

## Writing the scripts

- `run.sh` runs under `bashio` (`#!/usr/bin/with-contenv bashio`). Read options with `bashio::config`, check them with `bashio::config.has_value` and `bashio::config.true`, and log with `bashio::log.*`.
- Build `tailscale` and `tailscaled` arguments in the existing arrays (`TAILSCALE_FLAGS`, `TAILSCALED_FLAGS`) and expand them quoted, so values with spaces stay one argument.
- `install.sh` runs during the image build with `/bin/sh`. Keep it POSIX `sh`.
- The image is built on the user's device for `armhf`, `armv7`, `aarch64`, `amd64`, and `i386`. Don't add anything that only works on some of them.
- Match the indentation of the file you are editing.
- Run ShellCheck on scripts you change and don't add new warnings. For `run.sh`, pass `-s bash`.

## Safety rules

- **Never log the auth key.** Don't print `TAILSCALE_FLAGS`, the full `tailscale up` command line, or the add-on options.
- **Fail closed.** If a download, option check, or startup step fails, stop with a clear error in the add-on log. Don't fall back to a guessed version or continue half-configured.
- **Keep state in `/data`.** That's where `tailscaled` keeps its identity. Don't move it or delete it outside the documented `reset` option, or users will have to re-authenticate.
- **Don't widen privileges.** Don't add to `privileged`, `devices`, `map`, or `host_network` without maintainer agreement.

## Output for users

- Log messages should say what happened and what to do next, in plain words.
- Keep output short. Don't add banners, emoji, or promotional links.

## Testing

There is no automated test suite. Test changes by hand:

- Build the image for at least one architecture, for example:
  ```bash
  docker build --build-arg BUILD_ARCH=amd64 -t tailscale-addon-test tailscale
  ```
- Install it on a Home Assistant instance as a local add-on (copy `tailscale/` into the `/addons` share), then start it with the options your change affects.
- Check the add-on log, that the device appears in the Tailscale admin console, and that Home Assistant is reachable over Tailscale.
- For changes to `update-tailscale.yml`, run it on your fork with `workflow_dispatch`.

## Being honest about testing

- An image that builds is not an add-on that works. Say whether you ran it in Home Assistant.
- In the PR description, say exactly what you ran: the architecture, the Home Assistant OS or Supervised version, and the options you set, and what you didn't.
- Never claim an architecture works if you didn't run it there.

## AI disclosure

- Tick the AI box in the PR template and say which tool you used and how.
- Say what a human actually checked: what was read, what was run, and what was not.
- Non-maintainers may have only one AI-assisted PR open at a time.
- An agent must not approve or merge its own PR.

## Before you open a PR

- [ ] It's in scope, and it's one change
- [ ] There's an agreed issue, and the PR links it
- [ ] It's not a Tailscale version bump
- [ ] No new tools, packages, or dependencies, unless agreed
- [ ] Existing options and defaults still work
- [ ] `config.json` version bumped and `CHANGELOG.md` updated, if users will notice the change
- [ ] Built and run in Home Assistant, and ShellCheck passes on changed scripts
- [ ] The PR description says what changed, why, how it was tested, and how AI was used
