///|
test "zig_triple maps each target" {
  assert_eq(zig_triple(LinuxX64), Some("x86_64-linux-musl"))
  assert_eq(zig_triple(LinuxArm64), Some("aarch64-linux-musl"))
  assert_eq(zig_triple(DarwinArm64), Some("aarch64-macos"))
  assert_eq(zig_triple(DarwinX64), Some("x86_64-macos"))
  assert_eq(zig_triple(WindowsX64), Some("x86_64-windows-gnu"))
  assert_eq(zig_triple(WindowsArm64), Some("aarch64-windows-gnu"))
  assert_eq(zig_triple(Host), None)
}

///|
test "Target::parse accepts the seven names and nothing else" {
  assert_eq(Target::parse("linux-x64"), Some(LinuxX64))
  assert_eq(Target::parse("linux-arm64"), Some(LinuxArm64))
  assert_eq(Target::parse("darwin-arm64"), Some(DarwinArm64))
  assert_eq(Target::parse("darwin-x64"), Some(DarwinX64))
  assert_eq(Target::parse("windows-x64"), Some(WindowsX64))
  assert_eq(Target::parse("windows-arm64"), Some(WindowsArm64))
  assert_eq(Target::parse("host"), Some(Host))
  assert_eq(Target::parse("freebsd-x64"), None)
}

///|
test "Windows targets have names and a shared predicate" {
  assert_eq(WindowsArm64.name(), "windows-arm64")
  assert_eq(all_target_names(), [
    "linux-x64", "linux-arm64", "darwin-arm64", "darwin-x64", "windows-x64", "windows-arm64",
    "host",
  ])
  for name in all_target_names() {
    let target = Target::parse(name).unwrap()
    assert_eq(is_windows(target), name.has_prefix("windows-"))
  }
}

///|
test "Windows arm64 wrappers set the triple and filter host objects without header fixes" {
  let cc = cc_wrapper(WindowsArm64)
  assert_true(cc.contains("-target aarch64-windows-gnu -D_CRT_RAND_S"))
  for
    arg in [
      "-DMOONBIT_USE_SIMDUTF", "*/moonbit_simdutf.o", "*/simdutf.o", "*/libbacktrace.a",
    ] {
    assert_true(cc.contains(arg))
  }
  assert_false(cc.contains("-include"))
  assert_false(cc.contains("-idirafter"))
  assert_false(cc.contains("-DNAME_MAX"))
  let ar = ar_wrapper(WindowsArm64)
  assert_true(ar.contains("*/moonbit_simdutf.o"))
  assert_true(ar.contains("*/simdutf.o"))
  assert_true(ar.contains("exec zig ar"))
}

///|
#cfg(target="native")
async test "Windows arm64 wrappers execute with filtered arguments" {
  let dir = "_build/zig-cross-test"
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  assert_eq(
    run_wrapper(dir + "/cc-arm64", cc_wrapper(WindowsArm64), [
      "-c", "a.c", "-DMOONBIT_USE_SIMDUTF", "x/moonbit_simdutf.o", "y/simdutf.o",
      "z/libbacktrace.a", "-o", "out",
    ]),
    "cc -target aarch64-windows-gnu -D_CRT_RAND_S -c a.c -o out\n",
  )
  assert_eq(
    run_wrapper(dir + "/ar-arm64", ar_wrapper(WindowsArm64), [
      "rcs", "lib.a", "m.o", "p/moonbit_simdutf.o", "q/simdutf.o", "n.o",
    ]),
    "ar rcs lib.a m.o n.o\n",
  )
}

///|
test "Target::name is the inverse of parse" {
  for name in all_target_names() {
    assert_eq(Target::parse(name).map(fn(t) { t.name() }), Some(name))
  }
}

///|
test "cc_wrapper for a cross target sets the triple and the strip list" {
  let text = cc_wrapper(LinuxArm64)
  assert_true(text.has_prefix("#!/bin/sh\n"))
  assert_true(text.contains("zig cc -target aarch64-linux-musl -D_CRT_RAND_S"))
  assert_true(text.contains("-DMOONBIT_USE_SIMDUTF"))
  assert_true(text.contains("*/moonbit_simdutf.o"))
  assert_true(text.contains("*/simdutf.o"))
  assert_true(text.contains("*/libbacktrace.a"))
}

///|
test "cc_wrapper for the host strips nothing" {
  inspect(
    cc_wrapper(Host),
    content=(
      #|#!/bin/sh
      #|case "$(uname -s)" in Linux) unwind=-lunwind;; *) unwind=;; esac
      #|for a in "$@"; do case "$a" in -c) unwind=;; esac; done
      #|exec zig cc -D_CRT_RAND_S "$@" $unwind
      #|
    ),
  )
}

///|
test "ar_wrapper for a cross target strips the simdutf objects" {
  let text = ar_wrapper(DarwinX64)
  assert_true(text.has_prefix("#!/bin/sh\n"))
  assert_true(text.contains("*/moonbit_simdutf.o"))
  assert_true(text.contains("*/simdutf.o"))
  assert_true(text.contains("exec zig ar \"$@\""))
  assert_false(text.contains("libbacktrace"))
}

///|
test "ar_wrapper for the host strips nothing" {
  inspect(
    ar_wrapper(Host),
    content=(
      #|#!/bin/sh
      #|exec zig ar "$@"
      #|
    ),
  )
}

///|
/// Write `text` to `path`, replace `zig` by `echo`, run it with `args`, return stdout.
#cfg(target="native")
async fn run_wrapper(
  path : String,
  text : String,
  args : Array[String],
) -> String {
  let script = text.replace(old="exec zig", new="exec echo")
  @fs.write_text(path, script, permission=0o755)
  @process.run("/bin/sh", [path, ..args], stdout=Collect).stdout_text()
}

///|
#cfg(target="native")
async test "cc_wrapper drops the filtered arguments and keeps the order" {
  let dir = "_build/zig-cross-test"
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let out = run_wrapper(dir + "/cc", cc_wrapper(LinuxX64), [
    "-c", "a.c", "-DMOONBIT_USE_SIMDUTF", "x/moonbit_simdutf.o", "-O2", "y/simdutf.o",
    "z/libbacktrace.a", "-o", "out",
  ])
  inspect(
    out,
    content=(
      #|cc -target x86_64-linux-musl -D_CRT_RAND_S -c a.c -O2 -o out
      #|
    ),
  )
}

///|
#cfg(target="native")
async test "ar_wrapper drops the simdutf objects and keeps the order" {
  let dir = "_build/zig-cross-test"
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let out = run_wrapper(dir + "/ar", ar_wrapper(LinuxX64), [
    "rcs", "lib.a", "m.o", "p/moonbit_simdutf.o", "q/simdutf.o", "n.o",
  ])
  inspect(
    out,
    content=(
      #|ar rcs lib.a m.o n.o
      #|
    ),
  )
}

///|
/// Run the host `cc` wrapper with `uname` stubbed to print `os`. Return what the wrapper runs.
#cfg(target="native")
async fn run_host_wrapper(os : String, args : Array[String]) -> String {
  let dir = "_build/zig-cross-test/" + os
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  @fs.write_text(
    dir + "/uname",
    "#!/bin/sh\necho " + os + "\n",
    permission=0o755,
  )
  @fs.chmod(dir + "/uname", 0o755)
  let cwd = @env.current_dir().unwrap_or(".")
  let script = cc_wrapper(Host).replace(old="exec zig", new="exec echo")
  @fs.write_text(dir + "/cc", script, permission=0o755)
  let env = { "PATH": cwd + "/" + dir + ":/usr/bin:/bin" }
  @process.run("/bin/sh", [dir + "/cc", ..args], extra_env=env, stdout=Collect).stdout_text()
}

///|
#cfg(target="native")
async test "host cc wrapper adds -lunwind only for Linux link steps" {
  assert_eq(
    run_host_wrapper("Linux", ["a.o", "-o", "out"]),
    "cc -D_CRT_RAND_S a.o -o out -lunwind\n",
  )
  assert_eq(
    run_host_wrapper("Linux", ["-c", "a.c", "-o", "a.o"]),
    "cc -D_CRT_RAND_S -c a.c -o a.o\n",
  )
  assert_eq(
    run_host_wrapper("Darwin", ["a.o", "-o", "out"]),
    "cc -D_CRT_RAND_S a.o -o out\n",
  )
}

///|
test "cc_wrapper without a header fix has no header fix line" {
  assert_false(cc_wrapper(LinuxX64).contains("lib/runtime"))
  assert_eq(cc_wrapper(LinuxX64, header_fix=[]), cc_wrapper(LinuxX64))
}

///|
#cfg(target="native")
async test "cc_wrapper adds the header fix only to MoonBit C sources" {
  let dir = "_build/zig-cross-test"
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let linux = cc_wrapper(LinuxX64, header_fix=["-DNAME_MAX=255"])
  assert_eq(
    run_wrapper(dir + "/cc-fix", linux, [
      "-c", "/moon/lib/runtime/dir.c", "-DMOONBIT_USE_SIMDUTF", "-o", "dir.o",
    ]),
    "cc -target x86_64-linux-musl -D_CRT_RAND_S -DNAME_MAX=255 -c /moon/lib/runtime/dir.c -o dir.o\n",
  )
  assert_eq(
    run_wrapper(dir + "/cc-fix", linux, [
      "-c", "/p/.mooncakes/moonbitlang/async/src/fs/dir.c", "-o", "dir.o",
    ]),
    "cc -target x86_64-linux-musl -D_CRT_RAND_S -DNAME_MAX=255 -c /p/.mooncakes/moonbitlang/async/src/fs/dir.c -o dir.o\n",
  )
  assert_eq(
    run_wrapper(dir + "/cc-fix", linux, ["-c", "src/stub.c", "-o", "stub.o"]),
    "cc -target x86_64-linux-musl -D_CRT_RAND_S -c src/stub.c -o stub.o\n",
  )
  let darwin = cc_wrapper(DarwinArm64, header_fix=[
    "-idirafter", "/w d/it's/include",
  ])
  assert_eq(
    run_wrapper(dir + "/cc-fix", darwin, [
      "-c", "/moon/lib/runtime/fs.c", "-o", "fs.o",
    ]),
    "cc -target aarch64-macos -D_CRT_RAND_S -idirafter /w d/it's/include -c /moon/lib/runtime/fs.c -o fs.o\n",
  )
}

///|
#cfg(target="native")
async test "host cc wrapper adds the header fix to MoonBit C sources" {
  let dir = "_build/zig-cross-test"
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let host = cc_wrapper(Host, header_fix=["-DNAME_MAX=255"]).replace(
    old="$(uname -s)",
    new="Darwin",
  )
  assert_eq(
    run_wrapper(dir + "/cc-host-fix", host, [
      "-c", "/moon/lib/runtime/dir.c", "-o", "dir.o",
    ]),
    "cc -D_CRT_RAND_S -DNAME_MAX=255 -c /moon/lib/runtime/dir.c -o dir.o\n",
  )
  assert_eq(
    run_wrapper(dir + "/cc-host-fix", host, ["a.o", "-o", "out"]),
    "cc -D_CRT_RAND_S a.o -o out\n",
  )
}

///|
#cfg(target="native")
async test "the vnode shim compiles for macOS targets with the SDK values" {
  @fs.mkdir(
    "_build/zig-cross-test/shim/include/sys",
    recursive=true,
    allow_existing=true,
  )
  let dir = @fs.realpath("_build/zig-cross-test/shim")
  @fs.write_text(dir + "/include/sys/vnode.h", vnode_shim)
  @fs.write_text(
    dir + "/probe.c",
    (
      #|#include <stdio.h>
      #|#include <sys/attr.h>
      #|#include <sys/vnode.h>
      #|_Static_assert(VNON == 0 && VREG == 1 && VDIR == 2 && VBLK == 3, "vtype");
      #|_Static_assert(VCHR == 4 && VLNK == 5 && VSOCK == 6 && VFIFO == 7, "vtype");
      #|_Static_assert(VBAD == 8 && VSTR == 9 && VCPLX == 10, "vtype");
      #|_Static_assert(sizeof(fsobj_type_t) == 4, "fsobj_type_t");
      #|int kind(fsobj_type_t t) { switch (t) { case VDIR: return 1; default: return 0; } }
      #|
    ),
  )
  for triple in ["aarch64-macos", "x86_64-macos"] {
    let out = @process.run(
      "zig",
      [
        "cc",
        "-target",
        triple,
        "-c",
        "-o",
        dir + "/" + triple + ".o",
        "-idirafter",
        dir + "/include",
        dir + "/probe.c",
      ],
      stdout=Collect,
      stderr=Collect,
    )
    assert_eq(out.exit_code, 0, msg=out.stderr_text())
  }
}
