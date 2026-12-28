# AGENTS.md

Guidance for AI agents (and the people steering them) contributing to this repository. Read this before opening an issue or pull request. Human contributors are welcome to follow it too.

## What this project is

`hass-addons` is a Home Assistant add-on repository. It ships one add-on, **Tailscale** (`tailscale/`), which joins a Home Assistant instance to the user's Tailscale network.

Most users are Home Assistant users who add the repository from the UI, paste an auth key into the add-on's Configuration tab, and press Start. They don't read logs unless something breaks, and many reach Home Assistant remotely only through this add-on. If it fails to start after an update, they can lose remote access to their home. Judge every change from their point of view.

## A person has to be involved

We accept AI-assisted work. We don't review work that no person has read. If you are an agent:

- **Stop before you submit.** Don't open an issue or PR, or post a comment or review, on your own. Prepare the branch and a draft, then hand both to the person you are working for. Submit only after they have read the whole diff or draft and told you to go ahead. A request to "fix this and open a PR" made before they saw the result doesn't count.
- **Identify yourself.** Start the body of every AI-assisted issue and PR with this line:

  ```text
  AI-assisted: <tool and model> | Read by a person: <yes/no> | Run in Home Assistant: <yes/no>
  ```

  Start comments you write with `AI-assisted: <tool and model>`.

- **Don't answer for the person.** Write "yes" or tick a template box only if it really happened: they told you they read it, or one of you ran it. If you don't know, the answer is "no".
- **Use the template.** `gh pr create --body` and the API skip it, so copy in `.github/PULL_REQUEST_TEMPLATE.md` and fill it out, including the AI box and how you used the tool. For issues, use the headings from the matching form in `.github/ISSUE_TEMPLATE/`.
- **Let the person explain why.** They should say in their own words what problem they hit and why this change fixes it. They also need to understand the change well enough to answer review comments. Don't post generated replies they haven't read.
- **Non-maintainers may have only one AI-assisted PR open at a time.**
- **Never approve or merge your own PR.**

If nobody has read the code, don't open a PR. Open an issue that describes the problem instead: what happened, what you expected, the versions, and the add-on log with any keys removed. That is more useful to us than unread code. Report only problems someone has actually hit or reproduced, not ones guessed from reading the code.

PRs that no person has read will be closed without review.

## Scope

**In scope:**

- The Tailscale add-on: `Dockerfile`, `install.sh`, `run.sh`, `config.json`, and its docs (`README.md`, `DOCS.md`, `CHANGELOG.md`)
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
5. **No style-only churn.** Do not mix formatting changes into behavior changes. Home Assistant now calls add-ons "apps", and both words appear in this repository. Match the text around your change, and don't open PRs that only swap one for the other.
6. **Don't change user-facing behavior silently.** If a change makes a previously working configuration fail, connect differently, or change a default, say so plainly in the PR description and in `CHANGELOG.md`.
7. **Agree on it first.** A small bug fix can go straight to a PR. Anything bigger, including every new option, needs an issue where a maintainer has agreed. Link the issue if there is one (`Fixes #123`), but don't open one only to have something to link.
8. **Use conventional commit titles**, such as `fix: ...`, `feat: ...`, `docs: ...`, `ci: ...`, `chore: ...`. GitHub release notes are generated from PR titles (`.github/release.yml`), so write a clear title.
9. **Look for existing work.** Search open and closed issues and PRs first. Don't open a second PR for the same change, or bring back a declined idea unless you have new information.

## Versioning and the changelog

Home Assistant updates only when `version` in `tailscale/config.json` changes, and it shows `tailscale/CHANGELOG.md` to users before they update.

- The version is the Tailscale version plus one more number: `1.104.7.0` is Tailscale `1.104.7`, first add-on build.
- For a change users will notice (a fix, a new option, a changed default), bump the last number (`1.104.7.0` to `1.104.7.1`) and add a `CHANGELOG.md` entry under that version, written for users.
- Put the newest entry at the top. Its heading must be only the version, such as `## 1.104.7.1`, with no date, link, or other text. Home Assistant matches that line to pick which notes to show.
- Don't touch `TAILSCALE_VERSION` in the `Dockerfile`. The workflow owns it.
- Docs-only and CI-only changes need no version bump or changelog entry.

## Add-on options

Users' saved configuration must keep working after an update.

- Don't remove or rename an option in `config.json`. If one must go, keep accepting it, say in `DOCS.md` that it does nothing, and agree it in an issue first.
- New options must be optional (`?` in the schema) and default to the current behavior.
- Pass every `tailscale up` setting on every start, including when it is off or empty (`-flag=false`, `-flag=`), and add each flag only once. If a setting used last time is left out, `tailscale up` refuses to run and the add-on doesn't start. Copy the `if`/`else` blocks in `run.sh`. The exceptions are `force_reauth` and `reset`, which are one-time actions, and `login_server` (see `reset` in `DOCS.md`).
- Don't change the defaults in `options` (for example, `userspace_networking: true`) without maintainer agreement.
- Document every option in `DOCS.md` in the same style as the existing ones.

## Writing the scripts

- `run.sh` runs under `bashio` (`#!/usr/bin/with-contenv bashio`). Read options with `bashio::config`, check them with `bashio::config.has_value` and `bashio::config.true`, and log with `bashio::log.*`.
- Build `tailscale` and `tailscaled` arguments in the existing arrays (`TAILSCALE_FLAGS`, `TAILSCALED_FLAGS`) and expand them quoted, so values with spaces stay one argument.
- `install.sh` runs during the image build with `/bin/sh`. Keep it POSIX `sh`.
- The image is built on the user's device. Changes must work on both `aarch64` and `amd64`. `config.json` and `install.sh` still list `armhf`, `armv7`, and `i386`, which Home Assistant no longer supports. Leave those entries alone unless there's an agreed issue.
- Match the indentation of the file you are editing.
- Run ShellCheck on scripts you change and don't add new warnings. For `run.sh`, pass `-s bash`.

## Safety rules

- **Never log the auth key.** Don't print `TAILSCALE_FLAGS`, the full `tailscale up` command line, or the add-on options. Pass the key to `tailscale` only as a `file:` path, as `run.sh` does, because Tailscale's own error messages can repeat its arguments.
- **Fail closed.** If a download, option check, or startup step fails, stop with a clear error in the add-on log. Don't fall back to a guessed version or continue half-configured. The one exception is `cert_domain`: a certificate failure logs a warning and is retried later, so it never takes the tunnel down.
- **Keep state in `/data`.** That's where `tailscaled` keeps its identity. Don't move it or delete it, or users will have to re-authenticate. The `reset` option only resets Tailscale's settings; it doesn't delete this state.
- **Don't widen privileges.** Don't add to `privileged`, `devices`, `map`, or `host_network` without maintainer agreement.

## Output for users

- Log messages should say what happened and what to do next, in plain words.
- Keep output short. Don't add banners, emoji, or promotional links.

## Testing

There is no automated test suite, and please don't add one just to tick the tests box in the PR template. Leave it unticked and test changes by hand:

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

## Before you open a PR

- [ ] A person has read the whole diff, can explain it, and said to submit it
- [ ] The PR body starts with the `AI-assisted:` line, if AI was used, and includes the filled-out template
- [ ] It's in scope, it's one change, and nobody has already proposed it
- [ ] There's an agreed issue and the PR links it, unless it's a small bug fix
- [ ] It's not a Tailscale version bump
- [ ] No new tools, packages, or dependencies, unless agreed
- [ ] Existing options and defaults still work
- [ ] `config.json` version bumped and `CHANGELOG.md` updated, if users will notice the change
- [ ] Built and run in Home Assistant, and ShellCheck shows no new warnings on changed scripts
- [ ] The PR description says what changed, why, how it was tested, what wasn't, and how AI was used
