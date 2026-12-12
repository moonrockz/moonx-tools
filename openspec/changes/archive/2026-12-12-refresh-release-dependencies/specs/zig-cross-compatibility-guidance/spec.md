# Spec Delta

## MODIFIED Requirements

### Requirement: Actionable findings

Each finding SHALL have a stable code, severity, affected targets, explanation, evidence or applicability conditions, and a concrete next step. Guidance SHALL distinguish verified workarounds, experimental workarounds, and unknown compatibility; it SHALL NOT present an unavailable option as an executable remedy.

#### Scenario: Known runtime compilation limits
- **WHEN** doctor recognizes MoonBit 0.10.17+d971670cd, 0.10.18+6c83a7f62 or 0.10.20+65efd5b93 with the shipped affected runtime sources and Zig 0.17.0 or 0.17.1, or MoonBit 1.0.0-rc1+3c0520448 with its shipped runtime sources and Zig 0.17.1
- **THEN** it identifies the Linux NAME_MAX issue, macOS vnode header requirement, or Windows MSVC-only runtime issue for each applicable target
- **AND** the automatically selected Linux header injection and macOS `sys/vnode.h` shim are reported as active warning findings, with actual flags, on Linux and macOS hosts
- **AND** a restricted-runtime approach is labelled experimental until that mode is implemented and verified

#### Scenario: Assessed runtime without the NAME_MAX defect
- **WHEN** doctor recognizes MoonBit 1.0.0-rc1+3c0520448 with Moon 0.1.20261126, its stock runtime fingerprint and Zig 0.17.1, for linux-x64
- **THEN** the `ZC_LINUX_NAME_MAX` finding states that the MoonBit runtime includes `limits.h`, and that the wrapper adds `-DNAME_MAX=255` for moonbitlang/async C sources
- **AND** it does not say that the MoonBit runtime `dir.c` lacks `limits.h`

#### Scenario: Latest Zig with every assessed toolchain
- **WHEN** doctor detects MoonBit 0.10.17+d971670cd, 0.10.18+6c83a7f62, 0.10.20+65efd5b93, 1.0.0-rc1+3c0520448 or 1.0.0-rc2+ca74ebe6d with its assessed Moon version and stock runtime fingerprint, and Zig 0.17.1
- **THEN** doctor reports the assessed findings for that toolchain and no `ZC_TOOLCHAIN_UNVERIFIED`

#### Scenario: Assessed compiler with an unassessed Zig version
- **WHEN** doctor detects MoonBit 0.10.20+65efd5b93 with Moon 0.1.20261104 and its stock runtime fingerprint, but a Zig version other than 0.17.0 or 0.17.1
- **THEN** doctor reports `ZC_TOOLCHAIN_UNVERIFIED` instead of an assessed finding

#### Scenario: Toolchain version has not been assessed
- **WHEN** a detected toolchain version has no matching compatibility assessment
- **THEN** doctor reports that compatibility is unverified and gives a concrete validation command
- **AND** it does not claim that an old defect still exists solely because the version is newer

#### Scenario: Unverified validation command uses the assessed targets
- **WHEN** a user invokes `zig-cross doctor darwin-arm64 darwin-x64 windows-x64` with an unassessed toolchain
- **THEN** the `ZC_TOOLCHAIN_UNVERIFIED` command is `zig-cross build darwin-arm64 darwin-x64 windows-x64 -- <package-path>`
- **AND** the command contains only the finding targets and no repository-specific path, and its prerequisites tell the user to replace `<package-path>`

#### Scenario: MoonBit RC2 full runtime
- **WHEN** doctor detects MoonBit 1.0.0-rc2+ca74ebe6d, Moon 0.1.20261207, the stock runtime and Zig 0.17.1 for linux-x64 and darwin-arm64
- **THEN** it reports the Linux flag for async sources, acknowledges the runtime includes `limits.h` and reports the Darwin vnode shim
- **AND** it refuses sync mode with this toolchain

#### Scenario: Modified RC2 runtime
- **WHEN** doctor detects those RC2 tool versions with a different runtime fingerprint in full mode
- **THEN** it reports `ZC_TOOLCHAIN_UNVERIFIED`
