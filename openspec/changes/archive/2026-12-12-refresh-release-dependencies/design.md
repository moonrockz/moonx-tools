# Design

## Context

RC2 changes env.c and runtime.c. Its dir.c and fs.c match RC1, including the Linux limits header and Darwin vnode dependency.

## Goals / Non-Goals

Qualify RC2 with the pinned Zig while preserving older toolchains. Keep sync restricted to MoonBit 0.10.17 and retain the Windows full-runtime warning and error.

## Decisions

Add an exact assessment from the stock archive to avoid trusting modified runtimes. Keep the existing header flags. Use the same MoonBit release for Linux x64, macOS arm64 and both Windows hosts. Windows arm64 continues to use x64 emulation.

Update the pinned crypto import in the MoonBit test script alongside the modules. Keep core async and test wasm, wasm-gc, JS and native. Regenerate skills with the existing isolated task.

## Risks / Trade-offs

A compiler update can change native linking or generated JS declarations. Exercise Linux and Darwin cross-builds, host execution and the packed Node, Chromium and TypeScript consumers before release. CI covers both Windows host tasks and the older sync runtime.
