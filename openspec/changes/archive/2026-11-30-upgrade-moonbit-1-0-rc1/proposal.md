# Proposal

## Why

MoonBit `1.0.0-rc1+3c0520448` (Moon `0.1.20261126`) is the latest toolchain. The pin is `0.10.20+65efd5b93`. The standalone `moonbitlang/async` package is now also part of the standard library as `moonbitlang/core/async`, and upstream recommends core for new code. The other mise tools are also behind their latest versions. zig-cross doctor knows only the 0.10.x toolchains with Zig 0.17.0. With the new pins, it reports `ZC_TOOLCHAIN_UNVERIFIED`, and CI refuses the sync runtime contracts.

## What Changes

- Pin MoonBit `1.0.0-rc1+3c0520448` on every mise platform. The maintainers chose this release candidate deliberately, so the upgrade requirement no longer demands a stable release.
- Pin the latest mise tools: Node `26.13.1`, TypeScript `7.0.2`, Playwright `1.65.1`, OpenSpec `2.2.0`, jq `1.8.2`, lefthook `2.2.4` and Zig `0.17.1`. yamllint and git-cliff are already at their latest versions.
- Regenerate the OpenSpec skills with OpenSpec 2.2.0. The new layout keeps one copy in `.agents/skills/`, which Codex, Cursor and GitHub Copilot read. `.claude/skills/` and `.grok/skills/` link to it, and `.github/skills/` and `.cursor/skills/` are removed.
- Move `apps/pubman`, `apps/zig-cross` and every `scripts/*.mbtx` from `moonbitlang/async` to `moonbitlang/core/async`. Replace `moonbitlang/x/sys` `exit` with `moonbitlang/core/env` `exit`. Replace the deprecated `shell` package with `process.Cmd`. Bump `moonbitlang/x` to `0.5.9` (still used for crypto) and the test libraries to their latest versions.
- Replace the deprecated `link.js.exports` and `link.wasm-gc.exports` in `fixtures/pubman-consumer` with export attributes in source.
- zig-cross doctor:
  - Assess the 1.0.0-rc1 full runtime with Zig 0.17.1. Its runtime includes `limits.h` but still includes `sys/vnode.h`.
  - Support Zig 0.17.1, the latest Zig release, for every toolchain that doctor knows. Re-assess the 0.10.17, 0.10.18 and 0.10.20 full runtimes, the 0.10.17 sync runtime and the 0.10.15 no-fix check with Zig 0.17.1. Keep their existing 0.17.0 assessments.
  - An assessment records the Zig versions and runtime defects that were verified.
- CLI behavior of pubman and zig-cross does not change, apart from the doctor assessment results.

Out of scope:
- Zig versions other than 0.17.0 and 0.17.1, including 0.18 development builds.
- Migrating `moonrockz/moonspec` and `moonrockz/expect` to core async (separate repositories).
- Adding a `linux-arm64` mise platform.
- Making a release.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `zig-cross-compatibility-guidance`: the assessed toolchains and Zig versions, per-toolchain runtime defects in findings, the header fix scenarios for 1.0.0-rc1, and an upgrade requirement that allows a chosen release candidate.

## Impact

- `.config/mise/config.toml`, `AGENTS.md`, `README.md`, `apps/zig-cross/README.md`, the agent skill directories.
- `apps/pubman` and `apps/zig-cross` source, `moon.mod` and `moon.pkg`. Their published dependencies drop `moonbitlang/async`. Consumers that build zig-cross or pubman from source need a toolchain whose core has `async`.
- All 19 `scripts/*.mbtx` files and `scripts/features/*.feature` where they quote versions.
- `fixtures/pubman-consumer` package configuration.
- CI (`.github/workflows/ci.yml`): Zig 0.17.1 for the sync job, with no workflow edits expected beyond tool versions.
