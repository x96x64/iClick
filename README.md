# iClick

iClick draws a soft gray ring at the mouse pointer every time you click on macOS, like the click highlight in screen recordings and app demos, shown all the time and in every app. It is meant for anyone who records, streams or shares their screen and wants every click to be visible without turning on a highlight in each recording tool, and for anyone who likes to see where a click landed.

[![CI](https://github.com/x96x64/iClick/actions/workflows/ci.yml/badge.svg)](https://github.com/x96x64/iClick/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/x96x64/iClick)](https://github.com/x96x64/iClick/releases/latest)
[![Platform](https://img.shields.io/badge/platform-macOS-blue)](https://github.com/x96x64/iClick#requirements)
[![License](https://img.shields.io/github/license/x96x64/iClick)](https://github.com/x96x64/iClick/blob/main/LICENSE)

![The pointer clicks in the middle of the desktop, and a gray ring grows around it and fades out](docs/images/demo.gif)

## Overview

iClick is a single Swift file that runs in the background as a launchd agent. It has no Dock icon, no menu bar item and no window of its own. It starts when you log in, restarts by itself if it ever exits, and needs no Terminal window to keep running.

Each display is covered by a transparent window that lets every click pass through to the apps below it. When you press any mouse button, iClick draws a thin gray ring at the pointer that grows and fades out in about a quarter of a second. The ring is drawn above full-screen apps and on every Space, so it is always where you clicked.

The look is measured from the click highlight in a typical Screen Studio-style app demo, frame by frame at 60 frames per second: a mid-gray ring 2 points wide, with no fill or shadow, that grows from 18 to 43 points with an ease-out curve while it fades out linearly over 0.27 seconds. Mid gray stays visible on both light and dark backgrounds.

## Features

- A click ring for the left, right and other mouse buttons, on every display, Space and full-screen app.
- Clicks always reach the app under the pointer, because the overlay windows ignore the mouse.
- No permissions to grant. Watching mouse clicks needs neither Accessibility nor Input Monitoring access.
- Starts at login and stays running as the LaunchAgent `local.iclick`.
- One Swift file built with `swiftc`, and one zsh script to install, update and remove it. No third-party dependencies.

## Requirements

- macOS.
- The Xcode command line tools, which provide the `swiftc` compiler that the install script uses to build the agent on your own Mac (`xcode-select --install`). A full Xcode installation also works but is not required.

No package manager, runtime or other software is needed.

## Installation

Clone the repository and run the install script. It copies the source and the script to `~/Library/Application Support/iClick`, builds `iclick.swift` into a binary in that folder, writes `~/Library/LaunchAgents/local.iclick.plist`, and starts the agent at once.

```bash
git clone https://github.com/x96x64/iClick.git
cd iClick
zsh install.zsh
```

The installed copy does not depend on the clone, which can be moved or deleted afterwards. Running the script again rebuilds and restarts the agent, so the same command also updates an existing installation after you pull a newer version.

To uninstall, run the installed script with `--uninstall`. It stops the agent and removes the installed folder and the LaunchAgent property list. iClick writes no preferences, caches or logs and never asked for any permission, so removal leaves nothing else behind and there is nothing to revoke in System Settings. A clone of the repository, if you kept one, can be deleted like any other folder.

```bash
zsh ~/Library/Application\ Support/iClick/install.zsh --uninstall
```

## Configuration

The ring's size, width, color and timing are constants at the top of `iclick.swift`, in points and seconds, explained by the comments above them. To change the look, edit them in `~/Library/Application Support/iClick/iclick.swift` (or in the clone) and run the install script from that folder again. The script rebuilds the binary and restarts the agent, so the new look appears with the next click.

```bash
cd ~/Library/Application\ Support/iClick
zsh install.zsh
```

## Troubleshooting

The command `launchctl print gui/$(id -u)/local.iclick` shows whether the agent is running; a healthy agent reports `state = running`. If no ring appears, run the install script again, which rebuilds the binary and restarts the agent. If the build fails, check that `swiftc --version` works, and install or update the Xcode command line tools if it does not.

## Development and Contributing

Issues and pull requests are welcome, and [CONTRIBUTING.md](https://github.com/x96x64/iClick/blob/main/CONTRIBUTING.md) describes the build, the manual checks and the commit conventions. [AGENTS.md](https://github.com/x96x64/iClick/blob/main/AGENTS.md) records the conventions that AI coding agents and people follow when changing the code. Please follow the [Code of Conduct](https://github.com/x96x64/iClick/blob/main/CODE_OF_CONDUCT.md).

```bash
swiftc -O -o iclick iclick.swift
zsh install.zsh
```

There is no automated test suite. After a change, install the agent and click on each display to check the ring. Open a bug report at <https://github.com/x96x64/iClick/issues> with your macOS version and the output of `launchctl print gui/$(id -u)/local.iclick`.

## Versioning and Changelog

Releases follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html), and each release is an annotated `vX.Y.Z` tag on `main`. The repository has no release workflow, so the maintainer creates each release on the [Releases](https://github.com/x96x64/iClick/releases) page by hand, with the matching section of the changelog as its notes. Only the latest release receives fixes, and every notable change is listed in the [changelog](https://github.com/x96x64/iClick/blob/main/CHANGELOG.md), which follows the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Read it before updating, because it lists any change that affects how the agent is installed or behaves.

## Security

Report vulnerabilities privately through a GitHub security advisory, as described in [SECURITY.md](https://github.com/x96x64/iClick/blob/main/SECURITY.md), and not in a public issue. SECURITY.md also lists the supported versions.

iClick makes no network connections and needs no credentials. It runs as a background agent under your own account, only watches for mouse clicks and draws the ring, and asks for neither Accessibility nor Input Monitoring access. The install script writes only to `~/Library/Application Support/iClick` and `~/Library/LaunchAgents/local.iclick.plist`, and `--uninstall` removes both.

## License

iClick is licensed under the [MIT License](https://github.com/x96x64/iClick/blob/main/LICENSE). Contributions are accepted under the same license, as described in [CONTRIBUTING.md](https://github.com/x96x64/iClick/blob/main/CONTRIBUTING.md). The license applies to the code and the documentation in this repository, and it allows you to use, copy, modify and distribute them, including in commercial work, as long as the copyright notice and the license text are kept. Copyright is held by the iClick contributors. macOS and the Xcode command line tools belong to Apple and are not covered by this license.
