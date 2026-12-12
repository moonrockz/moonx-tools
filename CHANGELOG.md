# Changelog

All notable changes to `moonrockz/zig-cross` and `moonrockz/pubman` are listed here, newest first.
Versions follow [Semantic Versioning](https://semver.org); while the version
is 0.x, a minor release can contain breaking changes.

<!-- git-cliff: end of header -->

## [0.5.1] - 2026-12-12

`zig-cross doctor` now recognizes the stock MoonBit `1.0.0-rc2+ca74ebe6d` full runtime with Moon `0.1.20261207` and Zig `0.17.1`. It reports the Linux and macOS header workarounds for this combination and still flags modified runtimes as unverified. Sync mode remains limited to MoonBit `0.10.17+d971670cd`.

Both CLIs now use `moonbitlang/x` 0.5.10. The pubman consumer tests run with Node 26.15.0 and Playwright 1.66.0 (Chromium revision 1259).

### 🏗️ Build and CI

- Upgrade actions/checkout to v7 by @DamianReeves
- Upgrade to MoonBit 1.0.0-rc2 and refresh dependencies ([#27](https://github.com/moonrockz/moonx-tools/pull/27)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.5.0...v0.5.1

## [0.5.0] - 2026-11-30

`zig-cross doctor` now assesses the MoonBit `1.0.0-rc1+3c0520448` full runtime with moon `0.1.20261126` and Zig `0.17.1`. This runtime includes `limits.h` but still includes `sys/vnode.h` on macOS, so `ZC_LINUX_NAME_MAX` now says that the `-DNAME_MAX=255` flag is for `moonbitlang/async` C stubs, and the darwin shim stays. Zig `0.17.1` is also assessed for MoonBit 0.10.17 (full and sync), 0.10.18, 0.10.20 and the 0.10.15 no-fix check; Zig `0.17.0` stays accepted for the 0.10.x toolchains. zig-cross and pubman now run on `moonbitlang/core/async` and no longer depend on `moonbitlang/async` or `moonbitlang/x/sys`. A `doctor` probe now stops a tool as soon as its output passes 64 KiB, instead of collecting all of it first. The pinned toolchain is MoonBit `1.0.0-rc1+3c0520448` with Zig `0.17.1`, moonspec 0.13.0 and expect 0.8.0. This is a minor release because it adds a feature, the 1.0.0-rc1 and Zig 0.17.1 assessments.

### 🚀 Features

- *(zig-cross)* Assess MoonBit 1.0.0-rc1 and Zig 0.17.1 by @DamianReeves

### 🐛 Bug fixes

- *(zig-cross)* Stop a probe at the output limit while reading by @DamianReeves
- *(bootstrap)* Extract the core library without Expand-Archive ([#24](https://github.com/moonrockz/moonx-tools/pull/24)) by @DamianReeves

### 🚜 Refactoring

- Migrate zig-cross and pubman to moonbitlang/core/async by @DamianReeves
- *(scripts)* Migrate the task scripts to moonbitlang/core/async by @DamianReeves

### 📚 Documentation

- *(openspec)* Propose upgrade-moonbit-1-0-rc1 by @DamianReeves
- *(openspec)* Archive upgrade-moonbit-1-0-rc1 by @DamianReeves

### 🧪 Testing

- *(pubman)* Export the consumer fixture with #export_name by @DamianReeves

### 🏗️ Build and CI

- *(mise)* Keep MOON_HOME defined before MoonBit is installed by @DamianReeves
- Upgrade MoonBit to 1.0.0-rc1 and the latest tools by @DamianReeves
- Acknowledge the experimental core async packages by @DamianReeves
- *(scripts)* Use moonspec 0.13.0 and expect 0.8.0 without the async pin ([#25](https://github.com/moonrockz/moonx-tools/pull/25)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.4.1...v0.5.0

## [0.4.1] - 2026-11-07

`zig-cross doctor` now assesses the MoonBit `0.10.20+65efd5b93` full runtime with moon `0.1.20261104`. This toolchain has the same `NAME_MAX` and `sys/vnode.h` defects as 0.10.18, so `doctor` reports the active `ZC_LINUX_NAME_MAX` and `ZC_DARWIN_VNODE_HEADER` header fixes instead of `ZC_TOOLCHAIN_UNVERIFIED`. `ZIG_CROSS_RUNTIME=sync` stays assessed for MoonBit 0.10.17 only. pubman now protects its lock, staging and temporary directory cleanup from task cancellation. The pinned toolchain is MoonBit `0.10.20+65efd5b93` with moonspec 0.12.0. This is a patch release because the commit since 0.4.0 is a `build` change, as for the 0.10.18 assessment in 0.3.2.

### 🏗️ Build and CI

- Upgrade MoonBit to 0.10.20 ([#21](https://github.com/moonrockz/moonx-tools/pull/21)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.4.0...v0.4.1

## [0.4.0] - 2026-11-07

Native zig builds on Linux now compile `moonbitlang/async` 0.22.7. Its `fs.c` uses `O_PATH` after its own `#define _GNU_SOURCE`, and the `-include limits.h` flag of 0.3.2 came before that define, so glibc did not declare `O_PATH`. The `cc` wrapper now adds `-DNAME_MAX=255` (the Linux value) to MoonBit runtime and `moonbitlang/async` C sources instead, and `ZC_LINUX_NAME_MAX` describes the new flag. The new `windows-arm64` target cross-builds `aarch64-windows-gnu` PE binaries. The repository tasks and CI also run on Windows x64 and Windows arm64 hosts. The pinned toolchain is MoonBit `0.10.18+6c83a7f62` with `moonbitlang/async` 0.22.7. This is a minor release because it adds a feature, the `windows-arm64` target.

### 🚀 Features

- *(zig-cross)* Add Windows arm64 target and Windows host checks ([#18](https://github.com/moonrockz/moonx-tools/pull/18)) by @DamianReeves

### 📚 Documentation

- *(openspec)* Archive Windows arm64 target change ([#19](https://github.com/moonrockz/moonx-tools/pull/19)) by @DamianReeves

### 🏗️ Build and CI

- Upgrade MoonBit to 0.10.18 ([#17](https://github.com/moonrockz/moonx-tools/pull/17)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.3.2...v0.4.0

## [0.3.2] - 2026-10-31

Cross-build the MoonBit 0.10.17+ full runtime with zig for Linux and macOS targets, including MoonBit `0.10.18+6c83a7f62`. The `cc` wrapper adds `-include limits.h` for Linux targets and a minimal `sys/vnode.h` shim for darwin targets, only to MoonBit runtime and `moonbitlang/async` C sources. A Linux host can now build darwin targets without a macOS SDK. `zig-cross doctor` assesses MoonBit 0.10.18 and reports the `ZC_LINUX_NAME_MAX` and `ZC_DARWIN_VNODE_HEADER` warnings. CI uses Playwright 1.64.1 so that the pubman consumer checks run on Ubuntu 26.04 runners.

### 🐛 Bug fixes

- *(zig-cross)* Compile the MoonBit 0.10.17+ full runtime for Linux and macOS ([#13](https://github.com/moonrockz/moonx-tools/pull/13)) by @DamianReeves

### 📚 Documentation

- Archive completed pubman specs ([#12](https://github.com/moonrockz/moonx-tools/pull/12)) by @DamianReeves

### 🏗️ Build and CI

- Upgrade Playwright to 1.64.1 for Ubuntu 26.04 runners ([#14](https://github.com/moonrockz/moonx-tools/pull/14)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.3.1...v0.3.2

## [0.3.1] - 2026-10-26

Fix `zig-cross doctor` guidance for unverified toolchains. The `ZC_TOOLCHAIN_UNVERIFIED` next step now builds the assessed targets from `<package-path>` instead of always naming `linux-x64` and this repository's `fixtures/consumer`. Replace the placeholder with your package path and use the full runtime as the prerequisites explain. The README also documents finding severities and their report-status mapping.

### 🐛 Bug fixes

- *(zig-cross)* Use assessed targets in unverified next step ([#10](https://github.com/moonrockz/moonx-tools/pull/10)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.3.0...v0.3.1

## [0.3.0] - 2026-10-26

Upgrade to stable MoonBit `0.10.17+d971670cd` with actionable zig-cross guidance for users and agents. Run `moonx moonrockz/zig-cross@0.3.0 doctor linux-x64 --json` for a schema-version-1 report with detected tools, stable finding codes, applicability and recovery steps. Build/exec notices use stderr, and failed targets retain raw diagnostics plus a doctor hint.

Full runtime remains the default, with version/fingerprint-bound Linux header injection and detected local macOS SDK headers. Explicit `ZIG_CROSS_RUNTIME=sync` selects an experimental six-file synchronous runtime in a temporary toolchain view without editing the installed toolchain. It excludes the runtime's event loop, async filesystem, networking, processes, TLS, thread pools and watchers; consumers needing excluded symbols fail at link time and should use a native compiler on the target OS. Unknown/custom toolchains cannot inherit this whitelist.

Linux/macOS CI qualifies the upgrade, all five cross-target headers, doctor/stream contracts, host runtime APIs and dependencies, and pubman's installed Node/Chromium/TypeScript consumers and previews. Both tools share version 0.3.0. Windows output is link/header checked only: programs using OsString for arguments, environment variables or paths must still be built on Windows. See the [compatibility guide](https://github.com/moonrockz/moonx-tools/blob/v0.3.0/apps/zig-cross/README.md#moonbit-01017-compatibility) for mode selection and limits.

### 🚀 Features

- Upgrade MoonBit and add zig-cross doctor ([#6](https://github.com/moonrockz/moonx-tools/pull/6)) by @DamianReeves

### Fixes

- Emit each compatibility notice once for repeated build targets while preserving the requested build sequence.

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.2.0...v0.3.0

## [0.2.0] - 2026-10-25

First release of `moonrockz/pubman`, a CLI for packaging one MoonBit library as
a Mooncakes source release and a typed npm ESM package. The npm package exposes
JavaScript at its root and Wasm-GC at `/wasm`, with explicit author wrappers
and declarations for both entries.

Pubman provides `plan`, `pack`, `verify`, and `publish`, versioned JSON reports,
local-read-only dry runs, installed Node/Chromium/TypeScript verification,
and recovery from partial registry publication using the same verified bundle.
The repository releases pubman and zig-cross together at version 0.2.0.

### 🚀 Features

- *(pubman)* Add dual-registry release tool ([#4](https://github.com/moonrockz/moonx-tools/pull/4)) by @DamianReeves

### ⚙️ Maintenance

- Set up OpenSpec for coding agents ([#3](https://github.com/moonrockz/moonx-tools/pull/3)) by @DamianReeves

**Full changelog**: https://github.com/moonrockz/moonx-tools/compare/v0.1.2...v0.2.0

## [0.1.2] - 2026-10-17

First independent release of `moonrockz/zig-cross` from
[moonrockz/moonx-tools](https://github.com/moonrockz/moonx-tools), moved from
[moonrockz/smithy](https://github.com/moonrockz/smithy) `apps/zig-cross` with no CLI changes.

Package name, CLI commands (`build`, `exec`, `--help`, `--version`), target names
(`linux-x64`, `linux-arm64`, `darwin-arm64`, `darwin-x64`, `windows-x64`, `host`),
output paths (`_build/cross/<target>`), and wrapper behavior (`_CRT_RAND_S`,
host-only simdutf/libbacktrace stripping, Linux host `-lunwind`) are unchanged.
Module repository metadata now points to `moonrockz/moonx-tools`.

**Install:**

- `moonx moonrockz/zig-cross@0.1.2 --help`
