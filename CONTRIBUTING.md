# Contributing to Scrollable StatusBar

This guide is the operational contract for both **human contributors** and **AI
coding agents**. It covers the full workflow from raising an issue to shipping
a signed `.dmg` release on GitHub.

## 1. Before you start

Read these files first:

- [README.md](./README.md) — project overview, requirements, and current status
- [PRODUCT.md](./PRODUCT.md) — product scope, MVP boundaries, and v2+ roadmap
- [SECURITY.md](./SECURITY.md) — how to report vulnerabilities privately
- [openspec/config.yaml](./openspec/config.yaml) — OpenSpec 2.5.0 workflow
  configuration (`spec-driven` schema, project-scoped skills)

> **Current repo status:** Specification phase. No Xcode project, CI workflow,
> or GitHub remote exists yet. Items that depend on the GitHub remote are
> marked **pending remote setup**.

## 2. Raising issues and logging bugs

Use the GitHub issue templates in `.github/ISSUE_TEMPLATE/`:

- **Bug reports:** [bug-report.yml](./.github/ISSUE_TEMPLATE/bug-report.yml) —
  include actual vs. expected behavior, reproduction steps, app version/commit,
  macOS version + display setup (notch/external monitors), and enabled
  permissions (**Accessibility**, **Screen Recording**).
- **Feature requests:**
  [feature-request.yml](./.github/ISSUE_TEMPLATE/feature-request.yml) — include
  the problem statement, proposed behavior, target phase (MVP vs. v2+), and
  checkable acceptance criteria.

Do **not** open public issues for security vulnerabilities. Follow
[SECURITY.md](./SECURITY.md) instead.

## 3. Feature and bug workflow

```mermaid
flowchart LR
  A["Issue raised"] --> B{"Type"}
  B -->|Feature| C["Scope check vs PRODUCT.md"]
  B -->|Bug| D["Reproduce + note permissions"]
  C --> E["OpenSpec proposal / specs / design / tasks"]
  D --> F["Short-lived branch from main"]
  E --> F
  F --> G["Implement + unit tests + manual checks"]
  G --> H["PR to main + review"]
  H --> I["Merge to main & delete branch"]
  I --> J["Tag release (vX.Y.Z) -> sign & publish .dmg"]
```

- **New features:** Raise an issue → confirm scope against
  [PRODUCT.md](./PRODUCT.md) → create an OpenSpec change
  (`/openspec-propose`) → cut a short-lived branch from `main` → implement
  tasks with tests → open a PR → review → merge to `main`.
- **Bug fixes:** Log the bug → reproduce (write a failing unit test first when
  the bug is in pure logic) → cut a short-lived branch from `main` → fix →
  verify → open a PR → merge to `main`.
- **CODEOWNERS:** Not yet configured (no `.github/CODEOWNERS` file exists).
  Revisit when the GitHub remote is initialized.

## 4. Branching strategy, cutting branches, and commits

This repository uses **Trunk-Based Development**:

- **Default / long-lived branch:** `main` (always kept releasable).
- **Short-lived working branches:** Branch directly from `main` and merge back
  quickly. Do not create a long-lived `develop` branch.
- **Releases:** Cut annotated semantic version tags directly on `main` (for
  example `v0.1.0`, `v1.0.0`).

### Cutting a branch

Once a GitHub remote is configured and `main` has commits:

```bash
git switch main
git pull origin main
git switch -c feat/<issue-number>-short-description
```

Use these prefixes:

- `feat/<issue>-<slug>` — new features or OpenSpec changes
- `fix/<issue>-<slug>` — bug fixes
- `docs/<slug>` — documentation-only updates
- `chore/<slug>` — tooling, repo config, or release plumbing

### Commits and PR merging

- Use **Conventional Commits** (for example `feat: add menu bar toggle button`,
  `fix: clamp hidden bar to right screen edge`, `docs: add security policy`).
- Link issues in PR descriptions (for example `Closes #12`).
- **Recommended GitHub settings (pending remote setup):**
  - Merge strategy: **Squash and merge** (keeps trunk history linear)
  - Delete head branches automatically on merge
  - Branch protection / ruleset on `main`: require PR + passing checks before
    merge

*Unverified:* GitHub remote, branch protection rulesets, merge settings, and
`CODEOWNERS` could not be checked because no remote exists yet and `gh` config
is inaccessible from the current environment.

## 5. Getting started with development

### Prerequisites (verified in current dev environment)

- **macOS:** 26.6.2 (`arm64`) — target OS is macOS 26+ (Tahoe)
- **Xcode:** 27.3
- **Swift:** 6.4.4
- **OpenSpec CLI:** 2.5.0 (`@fission-ai/openspec`)
- **GitHub CLI (`gh`):** installed (configure auth after creating the remote)

### Local setup

```bash
# Once the GitHub remote exists, replace <owner> with your GitHub user/org
git clone https://github.com/<owner>/scrollable-statusbar.git
cd scrollable-statusbar

# Verify OpenSpec setup
openspec doctor
openspec list
```

### Initializing the GitHub remote (one-time maintainer step)

Because this repo has no remote yet, create the repository on GitHub and push
the initial trunk:

```bash
git add .
git commit -m "chore: initialize product spec, OpenSpec 2.5, and repo docs"

# Option A: using GitHub CLI
gh repo create scrollable-statusbar --private --source=. --remote=origin --push

# Option B: after creating an empty repo in the GitHub web UI
git remote add origin https://github.com/<owner>/scrollable-statusbar.git
git push -u origin main
```

*(Change `--private` to `--public` if you intend to open-source the repository.)*

## 6. Agentic SDLC

This repository uses **OpenSpec 2.5.0** with project-scoped skills in
`.agents/skills/` configured for `antigravity-cli` (see
[openspec/config.yaml](./openspec/config.yaml)).

- **Workflow phases:** `proposal → specs → design → tasks → apply → archive`
- **What agents may do autonomously:**
  - Read repo files and run read-only verification (`openspec doctor`,
    `openspec list`, `git status`, `git diff`)
  - Draft OpenSpec artifacts (`proposal`, `specs`, `design`, `tasks`)
  - Edit code and docs within the approved change scope and run local unit tests
- **What requires human confirmation:**
  - Changing product scope outside [PRODUCT.md](./PRODUCT.md)
  - Creating the GitHub remote, changing repo visibility, or editing GitHub
    branch protection rules
  - Code-signing identities, Developer ID certificates, notarization credentials,
    and pushing release tags or `.dmg` binaries
  - Interactive macOS privacy permission checks (**Accessibility** and
    **Screen Recording**)

## 7. Specs and artifacts

| Artifact | Location | Lifecycle | Git status |
|---|---|---|---|
| Product spec | [PRODUCT.md](./PRODUCT.md) | Living source of truth | Committed |
| OpenSpec config | [openspec/config.yaml](./openspec/config.yaml) | Updated on workflow changes | Committed |
| Active changes | `openspec/changes/<change-id>/` | `proposal → specs → design → tasks → implemented` | Committed |
| Archived changes | `openspec/changes/archive/` | Immutable history | Committed |
| Main specs | `openspec/specs/` | Updated when changes archive | Committed |
| Agent skills | `.agents/skills/` | Managed by `openspec init/update` | Committed |
| Local worksets / builds | `.openspec/worksets/`, `build/`, `DerivedData/`, `.build/` | Ephemeral | Gitignored (see [.gitignore](./.gitignore)) |

## 8. Documentation layout and naming conventions

```text
.
├── README.md                  # Landing page and current status
├── PRODUCT.md                 # Product scope, MVP, and v2+ roadmap
├── CONTRIBUTING.md            # This workflow contract
├── SECURITY.md                # Private vulnerability reporting
├── openspec/                  # OpenSpec 2.5.0 config, specs, and changes
├── .agents/skills/            # Project-local OpenSpec skills
└── .github/ISSUE_TEMPLATE/    # Bug report and feature request forms
```

- Use **sentence case** for headings and **kebab-case** for new Markdown files
  and OpenSpec change IDs.
- Keep one source of truth per topic. Link to [PRODUCT.md](./PRODUCT.md),
  [README.md](./README.md), and [SECURITY.md](./SECURITY.md) instead of
  duplicating their content here.
- When any deep runbook exceeds ~40–60 lines (for example a detailed release
  signing script), extract it to `docs/<topic>.md` and link to it from this file.

## 9. Testing, quality gates, and Definition of Done

### Testing strategy

No Xcode project or CI workflow exists yet. Once the MVP Xcode target is
created, follow the split defined in [PRODUCT.md](./PRODUCT.md#7-testing--verification-strategy):

- **Automated unit tests (`XCTest` / Swift Testing):** Pure logic only — item
  ordering, `Visible`/`Hidden` classification, `Codable` persistence in
  `UserDefaults`, notch/safe-area math, bar anchoring, and horizontal scroll
  bounds.
- **Manual verification checklist:** Required for OS-permission-gated flows
  (**Accessibility** clicks, **Screen Recording** on-demand capture and icon
  fallback, notched MacBook + external monitor, Launch at Login).

### Current local verification commands

```bash
openspec doctor
openspec list
git status
```

*(CI status checks and `xcodebuild test` commands will be added in the first
MVP OpenSpec change.)*

### Definition of Done (DoD)

- [ ] All automated tests pass (and OpenSpec checks show `openspec doctor` ok).
- [ ] Manual verification steps are completed for any permission, menu bar, or
      multi-monitor change.
- [ ] Documentation (`README.md`, `PRODUCT.md`, `CONTRIBUTING.md`, or OpenSpec
      artifacts) is updated to match the behavior change.
- [ ] Changes are surgical and scoped strictly to the linked issue or OpenSpec
      change.
- [ ] No secrets, signing certificates, or build artifacts (`*.dmg`,
      `DerivedData/`, `build/`) are committed.

## 10. Deployment, artifact storage, and distribution

Releases are distributed as **signed macOS `.dmg` installers** published to
**GitHub Releases** (not the Mac App Store).

### Versioning and release trigger

1. Confirm `main` is green and all MVP/release checks pass.
2. Bump the app version (`MARKETING_VERSION` / `CURRENT_PROJECT_VERSION`).
3. Create and push an annotated semantic version tag from `main`:

```bash
git switch main
git pull origin main
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
```

### Artifact build, signing, and distribution

- **Build & sign:** Archive the Release build with Xcode, code-sign with a
  Developer ID Application certificate, notarize with Apple (recommended for
  Gatekeeper), and package into a `.dmg`.
- **Storage & distribution:** Upload the signed `.dmg` (and optional SHA-256
  checksum) to the matching **GitHub Release** for the tag.
- **Automation status:** No `.github/workflows/` release pipeline exists yet.
  Until the Xcode project and signing secrets are configured, releases will be
  built, signed, and uploaded manually by the maintainer.
