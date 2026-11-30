# Design

## Context

See proposal.md for the motivation. What was observed before planning:

- The unchanged repository passes `moon check` (wasm, native) and `moon test --target wasm` with 1.0.0-rc1. The only new warnings are an unused `moonbitlang/async` import in `apps/zig-cross/moon.pkg` and the deprecated `link.js.exports` and `link.wasm-gc.exports` in the fixture.
- `moonbitlang/core/async` in 0.10.20 and 1.0.0-rc1 already has the post-migration API. Upstream's guide is `core/async/MIGRATION.md`.
- A script can mix `moonbitlang/core/async` with `moonrockz/moonspec` 0.12.x, which still depends on `moonbitlang/async` 0.22.4. `credentials.mbtx` ported to core async passed its moonspec feature under `moon test --deny-warn --target wasm`.
- The core async native code is in `<toolchain>/lib/runtime/*.c`, which the wrapper's existing `*/lib/runtime/*.c` pattern covers. In 1.0.0-rc1, `dir.c` and `watch_inotify.c` include `limits.h`, while `dir.c` and `fs.c` still include `sys/vnode.h` on macOS. The standalone `moonbitlang/async` 0.22.11 C stubs still have both defects.
- Doctor assessments are `(compiler, moon, fingerprint)` tuples with a hard-coded Zig `0.17.0`. Zig 0.17.1 is the latest Zig release; 0.18 exists only as development builds.
- Local MoonBit homes for 0.10.18 and 0.10.20 are in the mise installs. 0.10.15 and 0.10.17 install with the MoonBit install script into a scratch `MOON_HOME`.

## Goals / Non-Goals

**Goals:**
- The apps import neither `moonbitlang/async` nor `moonbitlang/x/sys`. Scripts import neither, except for a temporary `moonbitlang/async@0.22.11` pin, which the scripts that use moonspec or expect need (see Decision 7).
- No new deprecation warnings under the repository's `--deny-warn` checks.
- Doctor assessments are exact about the Zig version and the runtime defects that were verified.

**Non-Goals:**
- Changing the header-fix flags or the source patterns. `*/moonbitlang/async/*.c` stays for consumers of the standalone package.
- Pubman or zig-cross CLI changes beyond doctor findings.

## Decisions

1. **Per-assessment Zig versions and defects.**
   - Each assessment record holds the compiler, Moon version, runtime fingerprint, accepted Zig versions, and whether the runtime has the `NAME_MAX` defect.
   - Zig 0.17.1 is the latest Zig release, and every toolchain that doctor knows supports it.
   - 0.10.17: Zig 0.17.0 and 0.17.1, sync eligible.
   - 0.10.18 and 0.10.20: Zig 0.17.0 and 0.17.1.
   - 1.0.0-rc1: Zig 0.17.1, no runtime `NAME_MAX` defect.
   - The `old_toolchain` (0.10.15) no-fix check accepts Zig 0.17.0 and 0.17.1.
   - A Zig version is added to a toolchain only after that toolchain's runtime is cross-built with it.
   - Alternative considered: accept any Zig 0.17.x. Rejected, because the spec requires exact assessed versions and a patch release can change libc headers.
2. **Keep `ZC_LINUX_NAME_MAX` for 1.0.0-rc1 with accurate wording.** The wrapper still adds `-DNAME_MAX=255` to runtime and async sources. The definition is identical to the `limits.h` value, so it is harmless for the runtime and still needed for standalone async stubs. The finding text comes from the assessment, so it does not claim a runtime defect that 1.0.0-rc1 does not have.
   - Alternative considered: skip the flag for the 1.0.0-rc1 runtime. Rejected, because it adds per-source logic with no benefit and the spec scopes the flags only by path.
3. **Mechanical API migration following MIGRATION.md.**
   - `process.run` returns `ProcessResult` (`.exit_code`). `collect_output` becomes `run(stdout=Collect, stderr=Collect)`. `stdout=@stdio.stdout` becomes `stdout=Stdout`.
   - `fs.read_file(..).text()` becomes `read_text`. `write_file` becomes `write_text` or `write_binary`. `allow_exist` becomes `allow_existing`. `rmdir` becomes `remove(recursive=...)`.
   - `@shell.Cmd` becomes `@process.Cmd` with `run(stdout=Collect, ...)`, where timeouts and output limits come from `@async.with_timeout` and the result. Where a deprecated `shell` feature has no equivalent, keep the behavior through process and async primitives, not through the deprecated package.
   - `@io.Data` uses the split reader and writer traits. `@http.get` returns `(ResponseHeader, MessageBody)`. `@sys.exit` becomes `@env.exit`.
   - Text writes to stdio use `.text.write`.
4. **Imports.** Scripts import `moonbitlang/core/async[/pkg]` without a version, because it ships with the pinned core. Mooncakes imports stay pinned (`moonbitlang/x@0.5.9/crypto`, `moonrockz/moonspec@<latest>/async`, `moonrockz/expect@<latest>`). AGENTS.md is updated to match. Apps drop `moonbitlang/async` from `moon.mod` and keep `moonbitlang/x@0.5.9`.
5. **Fixture exports.** Use the `#export_name` attributes in `fixtures/pubman-consumer` that the 1.0.0-rc1 deprecation message names. The test-pubman contracts check that the same JavaScript and Wasm export names still appear in the packed tarball.
6. **OpenSpec 2.2.0 layout.** Accept the generated layout: real files in `.agents/skills/`, symlinks in `.claude/skills/` and `.grok/skills/`. The `.openspec-target` file lists every agent.
   - Alternative considered: copies per agent. OpenSpec 2.2.0 offers no copy mode.
7. **Shared async runtime for moonspec scripts.**
   - moonspec 0.12.1 and expect 0.7.0 still depend on `moonbitlang/async` 0.22.4. That version has its own event loop.
   - A script that also uses `moonbitlang/core/async` then crashed in its `main` (`current_coroutine` unwrap). Its feature tests, which do not call core I/O, passed.
   - `moonbitlang/async` 0.22.11 shares one runtime with core. The five scripts that import moonspec (`credentials`, `versions`, `test`, `publish`, `release`) therefore require `moonbitlang/async@0.22.11` under the alias `@standalone_async`, with a comment. Version resolution then picks 0.22.11 for moonspec and expect too.
   - Remove the pin when moonspec and expect move to core async.
   - Alternative considered: keep these scripts on the standalone package. Rejected, because the rest of the script would still mix two async APIs.
8. **Experimental core async packages.** Moon 0.1.20261126 warns when a package imports experimental `moonbitlang/core/async` packages. Both apps acknowledge the packages they use with `options("allow-experimental-packages": [...])` in `moon.pkg`. `.mbtx` scripts do not get this warning.

Backends and hosts:
- **wasm:** the moonx script backend, the default for both apps.
- **native:** both apps, with zig-cross `exec host`.
- **js and wasm-gc:** `supported_targets` keeps both apps on native+wasm. `fixtures/pubman-consumer` covers js and wasm-gc.
- **Hosts:** Linux, macOS and Windows hosts all run the scripts. Windows keeps its named skips.
- **Cross targets:** the six zig-cross targets for the 1.0.0-rc1 assessment.

## Risks / Trade-offs

- [1.0.0-rc1 is a release candidate, and the final 1.0 may change the API or runtime] → Pin exact versions. The doctor fingerprint makes a later toolchain report `ZC_TOOLCHAIN_UNVERIFIED` rather than wrong findings.
- [Mixing standalone async (through moonspec and expect) with core async in one program] → Require `moonbitlang/async@0.22.11`, which shares the core runtime (Decision 7). Run both the `main` and the tests of every moonspec script. When newer moonspec or expect versions that use core async are published, pin them and remove the 0.22.11 pin.
- [TypeScript 7 changes `tsc` behavior or rejects options in pubman's generated `tsconfig.json`] → `mise run test:pubman` runs both NodeNext and Bundler consumers. Adjust only the generated config, keeping the declaration contract in npm-distribution.
- [Node 26 or Playwright 1.65 changes the pubman consumer checks or browser download] → Covered by `test:pubman` locally and in CI.
- [Zig 0.17.1 changes the headers that the header fix depends on] → Cross-build the consumer fixture and zig-cross for all Linux and darwin targets, and run the sync contracts with a 0.10.17 home and Zig 0.17.1.
- [OpenSpec 2.2.0 symlinks are not followed on Windows checkouts without `core.symlinks`] → Agents on Windows can still read `.agents/skills/`. No repository task reads the symlinks.

## Migration Plan

Land everything in one PR, in reviewable commits. The final commit passes `mise run check`; intermediate commits compile:
1. Pin the toolchain and tools, and regenerate the skills.
2. zig-cross assessment.
3. App migration.
4. Script migration.
5. Archive the OpenSpec change.

Revert the PR to roll back. No published version changes until a later release PR.
