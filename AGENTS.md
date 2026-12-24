# AGENTS.md

This repository holds Swift overlays and frameworks built for the Darwin
ABI: libraries that programs compiled against Apple's SDKs can load in
place of Apple's own. Everything here is an independent, clean-room
reimplementation released under the MIT license. Compatibility is the goal;
the code must be ours.

These rules apply to every agent and every contributor. When a rule gets in
the way of making something work, the rule wins. If a task cannot be done
without breaking one, stop and say so.

The person who opens a pull request answers for every line in it. They must
be able to explain what a change does and why it follows these rules, in
their own words. "The agent wrote it" is never an answer to a reviewer.

## 1. What compatibility means here

A module's binary interface is fixed by the SDK and by what programs built
against it already contain. Our job is to provide that interface and the
behavior behind it.

- **Fixed by compatibility:** public and `@usableFromInline` declarations,
  their names, signatures, mangled symbols, generic signatures, the stored
  layout of `@frozen` types, enum cases and their order, and install names.
  These must match the SDK exactly, because compiled programs call them and
  inline code that depends on them.
- **Ours to design:** every function body, private and `fileprivate`
  declaration, helper type, internal data structure, algorithm, comment, and
  the way a file is organized.
- When a declaration only *looks* fixed, check: if no symbol or inlinable
  code depends on it, it is ours and should be written our own way.

## 2. Sources

### Allowed

- Apple's public developer documentation, read for behavior. Paraphrase it;
  never paste its prose into code or docs. Link to it instead.
- The SDK's `.swiftinterface` files and C headers, **for declarations
  only**: names, types, attributes, availability, and layout of frozen
  types. The SDK's `.tbd` stubs, for the list of exported symbols.
- Black-box observation of Apple's libraries through their public API on a
  machine you are entitled to use: call the API with chosen inputs and
  record the outputs, as a reproducible test.
- Private API, **as a last resort**: what a library of Apple's contains or
  exports and no public header or document describes. Only for that, the names
  and type encodings of classes, methods, properties and protocols may be
  listed through the Objective-C runtime, and private functions and methods
  called with chosen inputs. Public API never needs this: it is written from
  the public sources above (documentation, SDK headers and interfaces, `.tbd`
  stubs, and observation through the public API). Private API is observed only
  where compatibility needs it: a library exports it, or programs depend on
  it. Reading its code stays forbidden, as below. Each behavior learned this
  way is recorded in a test that names the OS version, and the pull request's
  Provenance note says what was observed. What observation can't settle stays
  a stub.
- Published standards and formats (C, POSIX, RFCs, the Swift ABI and
  mangling documents).
- Backtraces from a real Apple system that a person captured and supplied,
  used only to learn which public API calls which, and in what order.

### Never allowed

- **Apple's source code for the modules we reimplement**, whatever its
  license: for example, the overlay sources in the Swift repository
  (`stdlib/public/Darwin`, `stdlib/private/OSLog` and the like), Apple's
  open-source releases of the same frameworks, or any source that is leaked,
  confidential, or under NDA. Do not open it, search it, quote it, paste it
  into prompts or scratch files, or reproduce it from memory. If you have
  already read the source of the module you are working on, say so before
  writing its implementation, so someone else can.
- **Inlinable bodies in a `.swiftinterface`.** `@inlinable`,
  `@_alwaysEmitIntoClient` and `@_transparent` bodies there are Apple's
  code. You may rely on what they need from us (the declarations they call),
  never copy how they are written.
- Disassembly, decompilation, or instruction-level inspection of Apple
  binaries (dylibs, frameworks, the shared cache, Xcode's tools). `nm` on a
  binary or a `.tbd` to list exported symbol names is fine; reading code is
  not.
- Xcode, its SDKs, or any of their files, committed to this repository or
  redistributed. Build against the SDK on the machine; ship nothing from it.
- Code from any third-party project whose license is not declared,
  permissive, and compatible with MIT. Other compatibility projects may tell
  you *what* a behavior is, never *how* to write it, except the vendored
  packages listed below, which are kept here as they are.

### Open-source packages we patch

A package published under a permissive license (Apache-2.0, MIT, BSD) that
Apple ships, or builds from, may be fetched at a pinned release or commit
and built with our patches, instead of being reimplemented: swift.org's
runtime and standard library, swift-foundation, swift-system, swift-crypto. The fetched
source is never stored here; only our patches are, and each one is
written against that package's published sources, for a reason the patch
states. Every such package is listed, with its license, in the
module's README. This does not extend to Apple's own overlay sources for
the same modules (above), which stay off limits.

### Vendored MIT packages

A few independent MIT-licensed projects are kept here as source, with our
changes made in place, instead of being reimplemented:

- OpenSwiftUI, in `Frameworks/SwiftUI` and `Frameworks/SwiftUICore`;
- Compute, in `Frameworks/AttributeGraph`;
- OpenRenderBox, in `Frameworks/RenderBox`;
- OpenCombine, in `Frameworks/Combine`.

Each keeps its original `LICENSE`, and its README names the original
repository, the commit the sources were taken from, and what we changed
(renames, removed code paths, added files). A file under another permissive
license keeps its notice. Files we add to a vendored package carry no
notice of the original project, and anything a vendored package uses under another license
is fetched at build time, as above, not stored.

Vendored code stays inside its own folders. Clean-room code elsewhere in the
repository never copies from it; it may call it only through the
framework's interface, as any other layer would. No other project is
vendored without a maintainer's agreement and an entry in this list.

If you are not sure which side a source falls on, treat it as never allowed
and ask.

## 3. Writing an implementation

1. Start from the declarations the SDK fixes (Section 1).
2. Write down the behavior you need as a short spec in neutral terms: inputs,
   outputs, byte layouts, error cases. Base it on documentation and
   black-box observation, not on anyone's code.
3. Write the bodies from that spec, in your own structure.
4. Test against the spec, and where possible against Apple's library
   through its public API: same inputs, identical outputs.
5. Check that the exported symbols match the SDK
   (`Scripts/check-overlay.sh`), and list any that are still missing in the
   module's README.

For an Objective-C framework, [docs/REIMPLEMENTING.md](docs/REIMPLEMENTING.md)
describes the method and layout in full, from the first inventory to the
pull request.

## 4. Documentation comments

Every public declaration, including enum cases, has a short `///` comment
saying what it is or does, written in our own words. Do not paste or
lightly reword Apple's documentation; describe the behavior and, where it
helps, link to Apple's page. Quoting Apple's text is allowed only where its
license permits it.

A declaration that is only a stub, one whose body stops the program because
the behavior is not written yet (for example, the output of
`Scripts/stub-interface.py`), needs no comment. The comment is written with
the body, when the declaration gets real behavior.

## 5. Undocumented behavior

Apple's libraries sometimes do things their documentation does not say, and
programs depend on it. Reproduce such behavior only when:

- the documented behavior is not enough for compatibility,
- black-box observation (or another allowed source) shows the behavior,
- it happens for every caller, not one particular app, and
- you reproduce only what can be observed, not guessed internals.

Mark each one at the spot with a `QUIRK:` comment that states the observed
behavior, how it was observed and on which OS version, and the test that
pins it. Never key behavior on a bundle identifier, app name, or version
sniffing.

## 6. Layering

Mirror Apple's stack. If one framework sits on another, ours must be built
on ours, through that layer's public interface. Fix a problem in the lowest
layer it comes from. Lower layers never depend on higher ones.

## 7. Tests and checks

- Every behavior needs a test derived from documentation, a standard, or a
  recorded black-box observation.
- Cover edge cases and errors, not only the common path.
- Never weaken or delete a failing test to get a change through.
- Before finishing, review the whole diff for debugging leftovers: prints,
  dumps to files, environment-gated diagnostics, commented-out code.

## 8. Commits and pull requests

- One commit per file. When renaming or moving many files, one commit per
  folder, group, or module.
- Commit messages describe the change only. No trailers, no mention of AI
  tools or assistants, and no names of the projects this code was moved
  from.
- Commit nothing from Xcode or an SDK, and no `.DS_Store` files.
- Every pull request includes a short **Provenance** note: which sources
  informed the change (documentation, SDK declarations, black-box tests,
  supplied backtraces), and a statement that no source from Section 2's
  "never allowed" list was used. If whoever wrote the change had seen such
  source for that module, the note says so, and the change gets a review by
  someone who had not.
- A reviewer checks the diff for code that resembles Apple's implementation
  beyond the fixed declarations. An agent may not certify its own output.
- When the maintainer is the only reviewer, the maintainer may waive the
  requirement that the reviewer be someone other than the author. The
  maintainer's own review and merge then count as the review. This does not
  extend to the review required above for code written by someone who had
  seen the "never allowed" source.

## 9. When to stop and ask

Stop and ask a maintainer when:

- the right source, layer, or behavior is unclear,
- a task seems to need something from the "never allowed" list,
- a fix would only work for one application, or
- you notice that code you wrote may follow Apple's implementation. Discard
  it and start again from the spec.

## Building

See `README.md`. In short:

```sh
OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh os .build/swift-runtime
Scripts/check-overlay.sh .build/swift-runtime/libswiftos.dylib "$(xcrun --sdk macosx --show-sdk-path)/usr/lib/swift/libswiftos.tbd"
```
