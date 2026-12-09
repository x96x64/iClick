# Security Policy

## Supported Versions

Security fixes are made in the latest minor version only. Older versions are not patched; update by pulling the latest
release tag and running `zsh install.zsh` again, which rebuilds and restarts the agent.

| Version | Supported |
| ------- | --------- |
| 1.0.x   | Yes       |
| < 1.0   | No        |

## Reporting a Vulnerability

Do not open a public issue for a vulnerability. Report it privately through GitHub:
<https://github.com/x96x64/iClick/security/advisories/new>.

Include the version or commit, your macOS version, the steps to reproduce the problem and its effect. You can expect an
answer within a few days. A fix is released together with a security advisory that credits the reporter, unless the
reporter asks not to be named.

## Scope

`iclick` runs as a background agent under your own account. It makes no network connections, needs no credentials and
asks for no Accessibility or Input Monitoring access; it only observes mouse clicks and draws a ring in transparent
windows that ignore the mouse. `install.zsh` writes only the folder `~/Library/Application Support/iClick` and the
property list `~/Library/LaunchAgents/local.iclick.plist`, and removes them with `--uninstall`. Reports about unsafe
handling of paths in the install script, about the agent reading or exposing more than the position of a click, or
about a way to make it run code that the user did not install are in scope. Problems in macOS or in the Xcode command
line tools are out of scope; report them to Apple.
