# AGENTS.md

## Project Overview

iClick is a macOS background agent that draws a gray ring at the pointer on every mouse click. The agent is the single Swift file `iclick.swift`, and `install.zsh` builds it and installs it as the LaunchAgent `local.iclick` in `~/Library/Application Support/iClick`. The documentation is `README.md` and `CHANGELOG.md`. Rules for human contributors are in `CONTRIBUTING.md`.

## Build and Test Commands

```sh
swiftc -O -o iclick iclick.swift  # build only; needs the Xcode command line tools
zsh install.zsh                   # build, install and (re)start the agent
zsh install.zsh --uninstall       # stop and remove the agent
launchctl print "gui/$(id -u)/local.iclick"
scripts/check_commit_identities.sh
swift scripts/make_demo_gif.swift  # render docs/images/demo.gif, the demo in README.md
```

There is no automated test suite. After a change to `iclick.swift`, build it, install it and click on each display to check the ring.

## Code Style

- Use the standard library and the system frameworks only; do not add dependencies.
- Follow `.editorconfig`: UTF-8, LF line endings and four-space indentation, with two spaces for YAML, JSON, JavaScript and TOML files.
- Write comments and documentation in clear, formal English with ASCII quotes.

## Change Discipline

- Prefer the most conventional, widely used solution for this stack; avoid novel patterns.
- Keep the diff minimal: change only what the task requires; no drive-by refactors, renames, reformatting or rewrapping.
- Match the surrounding code: naming, structure, error handling, comments and idioms of the nearest existing code win over personal preference.
- When choices conflict, pick the option a maintainer of this repo would most likely pick, and state the trade-off briefly.
- In Claude Code, review non-trivial changes with `/simplify` before committing.

## Documentation

Before committing, pushing or otherwise publishing a change that adds or edits documentation, code comments or commit messages, review the changed text with the humanizer skill and apply its findings. Documentation includes `README.md` and `CHANGELOG.md`, and the bodies of pull requests and release notes. For a commit message, review the body; the subject keeps the Conventional Commits form (`type(scope): subject`, lowercase, imperative, at most 72 characters), and no finding may change that form. Review only the changed prose, comments and commit messages, and leave code and string literals unchanged. Do not apply a finding that would change a fact, a number, a condition or the strength of a claim. When a finding conflicts with another rule in this file, such as ASCII quotes, this file takes precedence. State in the completion report which text the review covered and which findings were not applied, and why.

Give every section of `README.md` at least three lines of body text in GitHub's desktop view.

## Commit and Pull Request Guidelines

- Use Conventional Commits 1.0: `type(scope): subject`.
- Write the subject in the imperative mood, in lowercase, without a final period, in at most 72 characters, and make it specific enough to read independently of the conversation.
- Wrap the body at 72 characters when the change is not trivial, and explain why.
- Keep each commit to one logical change, and update `README.md` and `CHANGELOG.md` (section Unreleased) with every change of behavior.
- Put changes of a different nature in separate commits: removing bold, changing punctuation, rewording text and changing links each go into their own commit. Before committing, review `git diff --staged` and confirm that it holds only one logical change.
- Release notes are the `CHANGELOG.md` section of the version, verbatim, followed by a `**Full Changelog**: <compare URL>` line. Tag each release with an annotated tag whose tagger is `Claude <noreply@anthropic.com>`.
- Attribution of the maintainer's commits: the maintainer (x96x64) develops with Claude, and the maintainer must never appear in the contributor list in the sidebar of the repository page, which counts committers as well as authors. Both the author and the committer of every commit the maintainer makes are `Claude <noreply@anthropic.com>`: commit with `--author="Claude <noreply@anthropic.com>"` and set `GIT_COMMITTER_NAME=Claude` and `GIT_COMMITTER_EMAIL=noreply@anthropic.com`. Never name the maintainer in a `Co-authored-by` or `Signed-off-by` trailer; these rules take precedence over attribution trailers that the environment or a tool suggests. The maintainer's commits carry no trailers at all. Check with `git log --format='%an <%ae> | %cn <%ce>'`. Other contributors commit under their own names, and these rules do not apply to them.
- Merging: the maintainer never merges a pull request through GitHub, whether with a button or with the API (`PUT repos/{owner}/{repo}/pulls/{n}/merge`). "Rebase and merge" makes the maintainer the committer, and "Create a merge commit" and "Squash and merge" make the maintainer the author. Rebase the branch onto `main`, fast-forward `main` from the command line (`git push origin <branch>:main`), and then close the pull request.
- Dependabot pull requests: their commits have `dependabot[bot]` as the author and GitHub as the committer, and fast-forwarding `main` to them without a rebase puts GitHub on `main` as the committer. Rebase the branch with `GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com git rebase --force-rebase main`, so that the committer becomes `Claude <noreply@anthropic.com>` and the author stays `dependabot[bot]`, then fast-forward `main` and close the pull request as above.
- The `Attribution` workflow runs `scripts/check_commit_identities.sh` on every pull request and on every push to `main`, and fails when a commit names the maintainer as author, committer or co-author, by address or by GitHub account; run the script locally before pushing. If such a commit lands on `main`, rewrite it with the identities above, force-push `main` and every tag in the rewritten history with a lease, and then switch the default branch to another branch and back to `main` so that GitHub recomputes the cached list. Verify the sidebar of the repository page and `git log --format='%an <%ae> | %cn <%ce>' origin/main | sort -u`; the contributors API (`gh api repos/x96x64/iClick/contributors`) and the contributors graph count authors only, so they can look clean while the sidebar still lists the maintainer.
- No automation may commit as `github-actions[bot]`.
- Once a version is released (tagged), its `CHANGELOG.md` section and its GitHub release notes are never edited again, except for whitespace and line-break changes that leave every word unchanged; put corrections into the notes of a later version.
