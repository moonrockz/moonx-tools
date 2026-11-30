# Tasks

## 1. Toolchain and tool pins

- [x] 1.1 Pin MoonBit `1.0.0-rc1+3c0520448` in the version field and every platform URL in `.config/mise/config.toml`. Pin Node 26.13.1, TypeScript 7.0.2, Playwright 1.65.1, OpenSpec 2.2.0, jq 1.8.2, lefthook 2.2.4 and Zig 0.17.1. Keep the uncommitted `MOON_HOME` fallback template. Verify that `mise install` succeeds and `mise exec -- moon version --all` reports moonc `v1.0.0-rc1+3c0520448` and moon `0.1.20261126`
- [x] 1.2 Run `mise run openspec:sync` with OpenSpec 2.2.0. Verify that `.agents/skills/` holds the skills, `.claude/skills/` and `.grok/skills/` link to them, and the removed `.github/skills/` and `.cursor/skills/` files are deleted in git
- [x] 1.3 Update the toolchain line, the task-script import rules (core async imports, `@env.exit`) and the skill locations in `AGENTS.md`, and the pinned toolchain line in `README.md`. Verify that `git grep 0.10.20+65efd5b93` matches only the history and zig-cross assessment entries

## 2. zig-cross assessment

- [x] 2.1 With MoonBit 1.0.0-rc1 and Zig 0.17.1, compile every `<toolchain>/lib/runtime/*.c` for x86_64/aarch64 linux-musl and linux-gnu without `-DNAME_MAX=255`, and for aarch64/x86_64 macos with and without the vnode shim. Record which ones fail. Verify that the result matches the design: no `NAME_MAX` defect, `sys/vnode.h` still needed
- [x] 2.2 With Zig 0.17.1, cross-build `fixtures/consumer` with the full runtime for linux-x64, linux-arm64, darwin-arm64 and darwin-x64 using MoonBit 0.10.17, 0.10.18 and 0.10.20 homes, and check that the 0.10.15 runtime still needs no fix. Verify that every build succeeds with the existing header fix
- [x] 2.3 Change the doctor assessment records to hold the accepted Zig versions and the runtime `NAME_MAX` defect:
  - Add 1.0.0-rc1 with Moon 0.1.20261126, the fingerprint that doctor computes, Zig 0.17.1 and no `NAME_MAX` defect.
  - Add Zig 0.17.1 to 0.10.17, 0.10.18, 0.10.20 and the 0.10.15 no-fix check.
  - Make the `ZC_LINUX_NAME_MAX` text, the sync refusal message, the missing-tool step and the `cli.mbt` help name the supported Zig versions.
  - Add white-box tests in `doctor_wbtest.mbt` for the spec scenarios:
    - the 1.0.0-rc1 assessment and its wording;
    - every assessed toolchain with Zig 0.17.1;
    - 0.10.20 with an unlisted Zig version reported as unverified;
    - sync with 0.10.17 and Zig 0.17.1.

  Verify with `moon test apps/zig-cross --target wasm`
- [x] 2.4 Update `apps/zig-cross/README.md` (assessed versions, Zig 0.17.1 as the required Zig, core async sources in `lib/runtime`). Verify that `mise run test:doctor` passes with the pinned toolchain

## 3. Migrate the apps to core async

- [x] 3.1 Migrate `apps/zig-cross` to `moonbitlang/core/async`, `core/async/process` (`Cmd` instead of `shell`) and `@env.exit`. Drop `moonbitlang/async` and `moonbitlang/x/sys` from its `moon.pkg` and `moonbitlang/async` from its `moon.mod`, and bump `moonbitlang/x` to 0.5.9. Verify with `moon check --deny-warn` and `moon test` for `apps/zig-cross` on wasm and native
- [x] 3.2 Migrate `apps/pubman` the same way (fs, process, io, stdio, exit). Verify with `moon check --deny-warn` and `moon test` for `apps/pubman` on wasm and native
- [x] 3.3 Replace `link.js.exports` and `link.wasm-gc.exports` in `fixtures/pubman-consumer` with export attributes. Verify that `moon build` of the fixture for js, wasm and wasm-gc has no deprecation warning and that `mise run test:pubman` passes with Node 26, TypeScript 7 and Playwright 1.65
- [x] 3.4 Run `mise run format`. Verify that `moon fmt --check` has no changes

## 4. Migrate the task scripts to core async

- [x] 4.1 Migrate the small scripts (`build`, `check`, `clean`, `format`, `hooks-install`, `lint`, `lint-moonbit`, `lint-yaml`, `openspec`, `test-scripts`, `validate-packages`) to core async and `@env.exit`. Verify that `mise run lint`, `mise run validate`, `mise run hooks:install` and `mise run openspec:sync` run, with no diff from the last of them
- [x] 4.2 Migrate the scripts that use moonspec (`credentials`, `versions`, `test`, `publish`, `release`), including `@http.get` in `release.mbtx`. Bump `moonrockz/moonspec` and `moonrockz/expect` to their latest published versions. Verify with `mise run test:scripts`, and record whether `moonbitlang/async` is still resolved, through moonspec or expect
- [x] 4.3 Migrate `test-consumer`, `test-doctor` (`@shell.Cmd` to `@process.Cmd`) and `test-pubman`. Verify with `mise run test:doctor`, `mise run test:pubman`, and `mise run test:consumer` with `ZIG_CROSS_SYNC_MOON_HOME` set to a MoonBit 0.10.17 home, so the sync contracts run with Zig 0.17.1
- [x] 4.4 Update version strings quoted in `scripts/features/*.feature`, if any. Verify that `git grep -n 'moonbitlang/async' -- scripts apps` matches only the zig-cross header-fix source pattern, its tests and docs, and the shared-runtime pin of design Decision 7

## 5. Integration checks

- [ ] 5.1 Run `mise run check` (lint, validate, test, build on wasm, wasm-gc, js and native) and `mise run test:native-zig`. Both pass
- [ ] 5.2 Run `openspec validate --all --strict`. It passes

## Workflow follow-up

- Archive the change with `openspec-archive-change` after review, in the same PR.
- A later release PR publishes the modules and verifies the installed CLI (Qualified stable-toolchain upgrade).
