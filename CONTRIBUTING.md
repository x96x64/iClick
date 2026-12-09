# Contributing

Thank you for helping with iClick. This guide describes how to build the agent, what a change must contain and how to
submit it. Please read the [Code of Conduct](CODE_OF_CONDUCT.md) first. The rules for AI coding agents and the
maintainer's own workflow are in [AGENTS.md](AGENTS.md).

## Development Setup

iClick is the single Swift file `iclick.swift`, built with `swiftc` from the Xcode command line tools. It uses the
standard library and the system frameworks only, so do not add dependencies. It runs on macOS only.

```sh
git clone https://github.com/x96x64/iClick.git
cd iClick
swiftc -O -o iclick iclick.swift  # build only
zsh install.zsh                   # build, install and (re)start the agent
zsh install.zsh --uninstall       # stop and remove the agent
```

## Tests and Style

There is no automated test suite. After a change to `iclick.swift`, build it, install it and click on each display to
check the ring. This command shows whether the agent is running:

```sh
launchctl print "gui/$(id -u)/local.iclick"
```

Follow `.editorconfig`: UTF-8, LF line endings and four-space indentation, with two spaces for YAML, JSON, JavaScript
and TOML files. Write comments and documentation in clear, formal English with ASCII quotes.

The demo at the top of `README.md`, `docs/images/demo.gif`, is rendered by `scripts/make_demo_gif.swift` on the
current desktop wallpaper, without the menu bar, the Dock or any window. The script keeps its own copy of the ring's
constants, so after changing the look in `iclick.swift`, change them there too and render the GIF again. The first run
may ask for Screen Recording permission; an image passed as an argument is used instead of the wallpaper.

```sh
swift scripts/make_demo_gif.swift
```

## Commit Messages

Commits follow [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/): `type(scope): subject`. Write
the subject in the imperative mood, in lowercase, without a final period, in at most 72 characters. Mark a breaking
change with `!` after the type. Wrap the body at 72 characters when the change is not trivial, and explain why.

Commit under your own name. Only the maintainer's own work done with Claude is committed with `Claude
<noreply@anthropic.com>` as both the author and the committer; `AGENTS.md` describes that rule. The `Attribution`
workflow runs `scripts/check_commit_identities.sh` on every pull request, and you can run the script locally before
pushing.

## Branches and Pull Requests

1. Create a branch from `main`, for example `fix/ring-size`.
2. Keep each commit to one logical change. Put changes of a different nature, such as rewording text and changing links,
   in separate commits.
3. Update `README.md` and the section Unreleased of `CHANGELOG.md` with every change of behavior.
4. Open a pull request against `main`. The `Attribution` check must pass.

Before you commit documentation, code comments or commit messages, review the changed text with the humanizer skill, as
`AGENTS.md` requires for every change. Once a version is released (tagged), its `CHANGELOG.md` section is never edited
again, except for whitespace and line-break changes that leave every word unchanged; put corrections into the notes of a
later version.

## License

Contributions are accepted under the [MIT License](https://github.com/x96x64/iClick/blob/main/LICENSE) that covers the
project; by opening a pull request, you agree that your contribution is licensed under it.
