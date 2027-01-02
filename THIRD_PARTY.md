# Third-party code and terms

tracy is MIT (`LICENSE`). This file lists every piece that comes from another
project, so those terms travel with the package.

## The Zig compiler and ZLS

- Upstream: the Zig compiler's `src/tracy.zig`, and Zig's fork of ZLS, which
  carries the same file.
- License: MIT, Copyright (c) Zig contributors. The full text is in
  `LICENSE-ZIG`, per its terms.

`src/root.zig` is adapted from that file. It keeps the option-gated
`Ctx`/no-op pair, `trace` and `traceNamed`, the plot, message, thread, frame,
and memory bindings, the `extern` declarations, and the source-location struct.
The changes:

- The module doc and a `///` comment on every public declaration.
- `tracy_options` replaces the compiler's `build_options` module.
- `callstack_depth` is a constant 10. The compiler makes it an option.
- The message functions follow the C client's v0.15.1 API: `Severity`, `log`,
  and `logCopy` call `___tracy_emit_logString` and
  `___tracy_emit_logStringL`. `message`, `messageColor`, `messageCopy`, and
  `messageColorCopy` are those at `info` severity, which is what the compiler's
  functions emit. The v0.13 message symbols are gone from the client.
- The memory `extern` declarations follow v0.15.1 and no longer pass the
  `secure` argument, which the client dropped.
- `___tracy_c_zone_context` carries the `connectionId` field that the client's
  header adds under `TRACY_ON_DEMAND`, so the Zig struct and the C struct agree
  in both modes.
- `TracyAllocator` follows the variant in ZLS and Exosphere rather than the
  compiler's: it asserts a non-empty length, reports a resize or a remap as a
  free and an allocation, and reports a failed remap to the caller without
  writing a message for it.

`src/root.zig` is checked by `ziglint fmt` and `ziglint` like the rest of
`src/`. A ziglint rule that fires on the vendored shape names the line it
exempts.

## Tracy

- Upstream: <https://github.com/wolfpld/tracy>
- Pinned tag: v0.15.1, in `build.zig.zon`
- License: BSD 3-Clause, in the fetched package's `LICENSE`, with the bundled
  libbacktrace license in `public/libbacktrace/LICENSE`

The C client is a dependency, not vendored code. `build.zig.zon` pins
`tracy_client` with `.lazy = true`. `build.zig` requests it through
`b.dependencyLazy` only when `enable` is true, so a build with `enable` false
never fetches it. When enabled, `build.zig` compiles `public/TracyClient.cpp`
into the module and adds the macros that select the client's behavior. The
package's release tarball carries none of it.

Zig strips the archive's top-level directory, so paths start at
`public/TracyClient.cpp` and the package hash covers those paths. To move the
tag:

1. Update the tag URL and hash in `build.zig.zon`.
2. Read `public/tracy/TracyC.h` and compare the `___tracy_*` declarations and
   `___tracy_c_zone_context` with what `src/root.zig` declares. A changed
   argument list or struct layout is a Zig change, not a copy.
3. Run `just client`. It compiles the client and emits every kind of event, so
   a link error or an ABI mismatch fails here.
4. Record the new tag here and in the CHANGELOG.

The Zig module talks to the client only through the functions in
`public/tracy/TracyC.h`. Those names, their argument lists, and the zone
context's layout are the contract between the two.
