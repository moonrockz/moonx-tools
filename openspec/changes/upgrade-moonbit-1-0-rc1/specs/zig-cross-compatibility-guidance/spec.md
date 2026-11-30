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
- **WHEN** doctor detects MoonBit 0.10.17+d971670cd, 0.10.18+6c83a7f62, 0.10.20+65efd5b93 or 1.0.0-rc1+3c0520448 with its assessed Moon version and stock runtime fingerprint, and Zig 0.17.1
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

### Requirement: Bounded isolated synchronous runtime

`ZIG_CROSS_RUNTIME=sync` SHALL select only the six validated synchronous runtime C units from the detected current toolchain in a temporary view. It SHALL require exact assessed compiler/build-tool versions, Zig version, and stock runtime fingerprints. It SHALL NOT mutate the installed toolchain, stub functions, reuse older runtime sources or activate implicitly. Full runtime SHALL remain the default.

#### Scenario: Explicit synchronous consumer build
- **WHEN** an eligible toolchain runs a sync-mode build
- **THEN** all six cross target formats can be built and checked without macOS SDK headers
- **AND** diagnostics identify the mode as experimental and list excluded runtime functionality

#### Scenario: Sync runtime with Zig 0.17.1
- **WHEN** `ZIG_CROSS_RUNTIME=sync` runs with stock MoonBit 0.10.17+d971670cd, Moon 0.1.20261023 and Zig 0.17.1
- **THEN** the sync runtime is selected, as with Zig 0.17.0
- **AND** the refusal message for an ineligible toolchain names Zig 0.17.0 or 0.17.1 as the assessed Zig versions

#### Scenario: Excluded functionality
- **WHEN** a sync consumer depends on excluded runtime APIs
- **THEN** compilation/linking fails with original diagnostics and a target-specific doctor hint
- **AND** the guidance directs the user to full runtime with a supported native compiler/host

#### Scenario: Unverified runtime selection
- **WHEN** sync mode is requested with an unknown version or altered runtime
- **THEN** the mode is refused with actionable guidance before child execution

### Requirement: Qualified stable-toolchain upgrade

All platform toolchain pins SHALL name the same independently verified MoonBit version: the latest stable release, or a later release candidate that the maintainers choose explicitly. Required repository checks, pubman installed consumers, cross-build consumers and production release verification SHALL pass for the upgraded candidate.

#### Scenario: Release qualification
- **WHEN** the upgraded implementation is landed
- **THEN** a subsequent normal release PR publishes both public modules through the existing validated workflow
- **AND** the installed CLI doctor, build and exec behavior is verified before completion

#### Scenario: Release candidate pin
- **WHEN** the maintainers pin MoonBit 1.0.0-rc1+3c0520448
- **THEN** every mise platform entry names that version and the repository checks, pubman consumers and cross-build consumers pass with it

### Requirement: Scoped MoonBit runtime header fix

In full runtime mode on a Linux or macOS host, the `cc` wrapper SHALL make the unchanged MoonBit runtime and moonbitlang/async C sources compile with Zig for Linux and darwin targets, without a macOS SDK. It SHALL add the fix flags only to C sources that match `*/lib/runtime/*.c` or `*/moonbitlang/async/*.c`. Sync mode, Windows targets, and the old 0.10.15 pin SHALL get no fix.

#### Scenario: Linux host builds darwin targets with MoonBit 0.10.18
- **WHEN** a user on a Linux host without a macOS SDK runs `zig-cross build darwin-arm64 darwin-x64 -- <package-path>` with MoonBit 0.10.18 and a package that uses moonbitlang/async
- **THEN** the runtime `dir.c` and `fs.c` and the async C stubs compile with the `sys/vnode.h` shim
- **AND** the build produces Mach-O executables for both targets

#### Scenario: Linux host builds darwin targets with MoonBit 1.0.0-rc1
- **WHEN** a user on a Linux host without a macOS SDK runs `zig-cross build darwin-arm64 darwin-x64 -- <package-path>` with MoonBit 1.0.0-rc1 and a package that uses moonbitlang/core/async
- **THEN** the runtime `dir.c` and `fs.c`, which contain the core async native code, compile with the `sys/vnode.h` shim
- **AND** the build produces Mach-O executables for both targets

#### Scenario: Linux targets get limits.h
- **WHEN** the wrapper for linux-x64 compiles `<toolchain>/lib/runtime/dir.c`
- **THEN** the zig command has `-DNAME_MAX=255`, the Linux `limits.h` value, before the original arguments
- **AND** the zig command does not force an include of `limits.h` or another header before the source

#### Scenario: Linux host compiles async sources that define feature-test macros
- **WHEN** `zig-cross exec host` on a Linux glibc host compiles moonbitlang/async 0.22.7 `src/internal/event_loop/fs.c`, which defines `_GNU_SOURCE` and uses `O_PATH`
- **THEN** the file compiles

#### Scenario: Darwin targets get the vnode shim
- **WHEN** the wrapper for darwin-arm64 compiles `<toolchain>/lib/runtime/fs.c`
- **THEN** the zig command has `-idirafter <target-dir>/zig/darwin-arm64/include` before the original arguments
- **AND** that directory holds a `sys/vnode.h` with only `enum vtype`, `VNON` = 0 to `VCPLX` = 10, as in the macOS SDK

#### Scenario: Other C code is not changed
- **WHEN** the wrapper compiles a C source that is not a MoonBit runtime or moonbitlang/async source
- **THEN** the zig command has no header fix flags

#### Scenario: Unassessed toolchain gets the fix with a notice
- **WHEN** an unassessed toolchain runs in full runtime mode for linux-arm64 and darwin-x64
- **THEN** the wrapper applies the header fix
- **AND** the `ZC_TOOLCHAIN_UNVERIFIED` message names those targets and the fix, and doctor does not report `ZC_LINUX_NAME_MAX`
