# Security policy

## Supported versions

This project is currently in the specification phase (pre-release). Security
fixes will apply to the latest tagged release on the `main` branch once the
first release ships.

| Version | Supported |
|---|---|
| `main` (pre-release) | Active development |

## Reporting a vulnerability

Do **not** report security vulnerabilities in public GitHub issues, pull
requests, or discussions.

Because this app requests macOS **Accessibility** and optional **Screen
Recording** permissions and distributes non-sandboxed signed `.dmg` artifacts,
report any security issue privately:

1. Once the GitHub repository remote is created, use GitHub **Private
   vulnerability reporting** (**Security** tab → **Advisories** → **Report a
   vulnerability**).
2. Until the remote is live, contact the repository maintainer directly.

Include the following details in your report:

- Affected version, git tag, or commit hash
- macOS version and chip architecture (for example macOS 26.6.2, `arm64`)
- Whether Accessibility and Screen Recording permissions were enabled
- Steps to reproduce the issue and the observed impact
- Any suggested fix or mitigation (optional)

## Response expectations

- Acknowledgement within 72 hours
- Initial assessment and severity triage once reproduced
- Coordinated fix and release note credit upon resolution (if desired)

## Security considerations

- **Non-sandboxed app:** Direct distribution requires running outside the Mac
  App Store sandbox so Accessibility and window APIs can function.
- **Permissions scope:** Request only **Accessibility** (required to inspect
  and click menu bar items) and **Screen Recording** (optional, on-demand icon
  capture only).
- **Code signing and notarization:** Release `.dmg` builds must be code-signed
  with a Developer ID certificate before distribution on GitHub Releases.
