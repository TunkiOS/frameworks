# ABI inventory

Lists what the installed SDKs declare and export for each framework and target,
and measures the frameworks in this repository against it.

```sh
Scripts/abi-inventory/abi-inventory.py scan     # read the SDKs
Scripts/abi-inventory/abi-inventory.py build    # build the frameworks here
Scripts/abi-inventory/abi-inventory.py report   # write docs/ABI-PROGRESS.md and docs/ABI-UNDOCUMENTED.md
```

`--framework <name>` and `--target <name>` (both repeatable) limit any of them.
It needs a Mac with Xcode. The targets are arm64 and x86_64 macOS, arm64 iOS,
and both architectures of the iOS simulator and Mac Catalyst, at the
repository's deployment targets.

## What is measured

A manifest under `.build/abi-inventory/sdk/<target>/` holds, for one framework:
its install names and re-exported libraries, its exports by kind (classes and
metaclasses, instance variables, weak and thread-local symbols), and from its
public headers the classes, categories, protocols and their optional members,
selectors and type encodings, properties, C functions and data, enumerator
values and record layouts. Declarations unavailable to the target are left out.

`report` also writes, per framework and target, the names behind each count:
`coverage/<target>/<Framework>.json` and
`undocumented/<target>/<Framework>.txt`. SDK content stays under `.build` and is
never committed.

`frameworks.json` is this project's own record of the identities in scope: what
each is, how far its behavior goes, and which platform capabilities it needs.

`--consumer <file>` adds the columns that count the SDK classes and protocols
another implementation already registers. The file maps each framework to
`{"classes": [...], "protocols": [...]}`.

## USRs of a replacement's headers

`Scripts/check-framework-abi.sh` matches a built framework's declarations to the
SDK's by clang USR. clang puts the header's file name in the USR of a typedef,
a macro (with its offset in the file) and a `static` or `static inline`
function or `static const` variable when the header is not a system header:
`c:UIGeometry.h@F@UIEdgeInsetsMake` where the SDK has `c:@F@UIEdgeInsetsMake`.
A replacement found through `-F` is read that way, so these declarations are
listed as missing although they match.

```sh
Scripts/abi-inventory/abi-inventory.py system-usrs <candidate>/<Framework>.json
```

rewrites those USRs in SDKScan manifests to the system-header form. Other USRs,
and the Swift declarations', are left as they are.

`Scripts/check-framework-abi.sh` does not call it yet, so the report that script
writes still lists these declarations as missing. The script scans the candidate
and runs `sdk-scan coverage` in one go, which leaves no point to run the command
by hand in between. Until the script has this line, after the candidate scan and
the overlay merge and before `sdk-scan coverage`, the rewrite has no effect on
the check:

```sh
python3 Scripts/abi-inventory/abi-inventory.py system-usrs "$output/candidate/$framework.json"
```

A declaration matched this way is then compared like any other, so one whose
availability differs from the SDK's moves from the missing list to the
mismatched one.

## Limits

- An export is documented when a public header of any scanned framework
  declares it. Swift exports are matched to the public symbol graph by their
  mangled names; those left over are listed as unmatched, to be sorted by each
  framework's audit.
- "Differing" compares declarations as scanned. It does not compare property
  behavior, generics or nullability.
- A framework whose build here fails, or that is not built for a target, has no
  count of missing symbols. Frameworks built with CMake are not measured.
- Matching the inventory does not show that a framework behaves correctly.

## Tests

```sh
python3 -m unittest discover -s Scripts/abi-inventory/tests
```
