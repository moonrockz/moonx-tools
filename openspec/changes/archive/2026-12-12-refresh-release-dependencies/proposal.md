# Proposal

## Why

The December MoonBit release candidate changes the native runtime fingerprint. Without an assessment, zig-cross reports the new stock toolchain as unverified.

## What Changes

- Pin MoonBit 1.0.0-rc2 across supported hosts and assess its full runtime with Zig 0.17.1.
- Update moonbitlang/x in both apps and the pubman test script, plus Node, Playwright, OpenSpec, Lefthook and actions/checkout.
- Keep existing assessments, sync eligibility, CLI syntax and publication steps unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `zig-cross-compatibility-guidance` recognizes the RC2 stock runtime and distinguishes it from modified installs.

## Impact

Both mooncakes modules ship the dependency update. Contributors and CI use the refreshed tooling and matching Chromium download.
