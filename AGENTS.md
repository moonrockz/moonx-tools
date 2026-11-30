# Agent Instructions

MoonBit monorepo for command-line tools runnable with `moonx`. Currently holds
`apps/zig-cross` (`moonrockz/zig-cross`) and `apps/pubman` (`moonrockz/pubman`). See [README.md](README.md) for usage.

## Toolchain

- `mise` installs and pins every tool (`.config/mise/config.toml`). Run `mise trust` and then `mise install` once.
- MoonBit `1.0.0-rc1+3c0520448` (Moon `0.1.20261126`), Zig `0.17.1`. Change the MoonBit version in the version field and in each URL together.
- `windows-arm64` uses MoonBit's x64 archive under emulation. The mise post-install hook completes core, `moonx` and the registry on every supported host; mise sets `MOON_HOME` to that install.
- General repository tasks support Windows. Tests print skips for pubman on every backend and zig-cross on native; zig-cross itself still needs Linux or macOS.
- `moon.work` lists workspace members (`apps/*`, `fixtures/*`). `moon build`, `moon test`, `moon check`, `moon fmt` at the root act on all of them.

## OpenSpec

- OpenSpec is pinned through mise. Project context and artifact rules are in `openspec/config.yaml`.
- Keep current specifications in `openspec/specs/`, active changes in `openspec/changes/`, and completed changes in `openspec/changes/archive/`.
- Workflow skills are generated in `.agents/skills/`, which Codex, Muse, GitHub Copilot and Cursor read. `.claude/skills/` and `.grok/skills/` hold symlinks to it.
- Plan with `openspec-propose`, implement with `openspec-apply-change`, and finish with `openspec-archive-change`. Invoke skills with `$` in Codex and `/` in Claude, Copilot, Muse, Cursor, and Grok.
- After changing specs or proposals, run `openspec validate --all --strict`.
- Regenerate skills with `mise run openspec:sync` after upgrading the pinned CLI. This fixes the workflow set to `core` and delivery to `skills` using an isolated config under `_build/`, preserving global preferences.

## Task scripts

Write task automation as standalone MoonBit `.mbtx` scripts, not bash/PowerShell. See Smithy's `AGENTS.md` pattern.

The two `scripts/bootstrap/complete-moonbit.*` scripts are the exception. They install
the core library before MoonBit scripts can compile and run through mise's post-install hook.

- Put the script in `scripts/` and run it with `moonx scripts/<name>.mbtx`.
- Declare its mise task in `.config/mise/config.toml`: `run = "moonx scripts/<name>.mbtx"`.
- Use the standard library for I/O: `moonbitlang/core/async/process`, `moonbitlang/core/async/fs` and `moonbitlang/core/async/stdio` for processes/files/stdio, and `moonbitlang/core/env` for args, env and `exit`. Core imports take no version. Pin each mooncakes import: `"moonbitlang/x@0.5.9/crypto"`. Do not add the standalone `moonbitlang/async` package. The one exception: a script that imports `moonrockz/moonspec` or `moonrockz/expect` also requires `"moonbitlang/async@0.22.11" @standalone_async`, because those libraries still use the standalone package and only 0.22.11 and later share the core async runtime.
- `@env.args()` has the binary at index 0; task args start at 1.
- A `.mbtx` file cannot start with a shebang; keep the toml task declaration.
- Exit non-zero on failure.

## Checks

`mise run lint` and `mise run validate` must pass before push. `mise run check` runs lint, validate, test, build (what CI runs). `mise run format` before committing MoonBit code. Commits use Conventional Commits, no AI attribution.

- `mise run test:native-zig` runs native tests with zig (`exec host`).
- `mise run test:consumer` cross-builds `fixtures/consumer`, runs `exec host`, and cross-builds `apps/zig-cross` with the full runtime for the Linux and macOS targets.
- `mise run test:doctor` (also part of `test:consumer`) checks that the pinned toolchain refuses `ZIG_CROSS_RUNTIME=sync`. Sync is assessed only for MoonBit `0.10.17+d971670cd`. Set `ZIG_CROSS_SYNC_MOON_HOME` to a complete 0.10.17 MoonBit home to run the sync runtime contracts with it; CI does this.
- `mise run test:pubman` packs one library fixture and verifies installed Node/Chromium/TypeScript consumers, previews, and fake registries.
- `mise run test:scripts` runs script tests (`scripts/features/*.feature` via moonspec).

## Release

`moonrockz/zig-cross` and `moonrockz/pubman` publish to mooncakes.io + GitHub Releases, recorded in `CHANGELOG.md` (git-cliff, `cliff.toml`).

- All modules share one version; root `moon.mod` is source of truth. `mise run validate:versions` fails on mismatch; `moonx scripts/versions.mbtx set X.Y.Z` rewrites.
- `mise run release:prepare [X.Y.Z]` computes next version, sets it, prepends CHANGELOG, opens draft PR on `release/vX.Y.Z`. Replace highlights placeholder, then `mise run release:refresh` and merge.
- Release workflow (`.github/workflows/release.yml`): `plan` → `validate` (check + test:scripts + test:consumer + versions check) → `publish` (mooncakes.io, idempotent) → `verify` (moonx with retries) → `release` (notes-only GitHub release). Dry runs (PRs, `dry_run`) stop after validate. Runs are serialized (`concurrency: release`).
- Needs org secret `MOONCAKES_USER_TOKEN` (`release:credentials` → `$MOON_HOME/credentials.json`).
