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

`Scripts/check-framework-abi.sh` runs it on the candidate's manifest, after the
candidate scan and the overlay merge and before `sdk-scan coverage`.

A declaration matched this way is then compared like any other, so one whose
availability differs from the SDK's moves from the missing list to the
mismatched one.

## Swift declarations written differently

`sdk-scan coverage` lists a Swift declaration of the SDK as missing or changed
when the replacement's symbol graph has none with its USR, or has one whose
text differs. Two kinds of those are the SDK's entry points written another
way, and the graphs alone cannot tell them from real differences:

- `compilerDerivedSwiftMembers`: `==`, `hash(into:)` and `hashValue`. The
  SDK's module is read from its textual interface, which prints the members the
  compiler derives; the replacement's binary module leaves them out of its
  graph.
- `storedSwiftPropertiesBehindCustomMirrors`: a property the SDK computes
  (`{ get set }`) and the replacement stores. A program reaches either through
  the same accessors unless the type is frozen, and sees the field only if
  `Mirror` walks the type's storage.

```sh
Scripts/abi-inventory/abi-inventory.py swift-declarations <report> \
    --reference <reference>/<Framework>.json --candidate <candidate>/<Framework>.json \
    --reference-abi <SDK module>.abi.json --candidate-abi <built module>.abi.json \
    --symbols <candidate>/<Framework>.symbols
```

moves the declarations a rule explains out of the report's
`missingSwiftDeclarations` into the list of that rule, and writes what each
rule shows under `swiftDeclarationRules`. The rules read the compiler's ABI
descriptors of both modules (`swift-api-digester -dump-sdk -abi` for the SDK's;
the `.abi.json` the build writes beside the replacement's module), which say
what the graphs do not: whether a member is implicit, whether a property has
storage, whether a type is frozen, and what it conforms to.

A declaration is explained only when every condition of a rule holds
(`abi/swiftdecls.py`):

- derived member: the replacement's descriptor has the declaration under the
  same USR and marks it implicit; it is one of the three requirements above;
  the type conforms to the protocol in both descriptors; mangled name, types
  (by USR, with default arguments and ownership), accessors and availability
  are the same; and the binary exports the function, or the getter and the
  property descriptor.
- stored property: the two texts differ by ` { get set }` and nothing else; the
  SDK's descriptor has no storage for it and the replacement's has; the type is
  frozen in neither and `CustomReflectable` in both; mangled name, type and
  availability are the same; and the binary exports every accessor the SDK
  declares and the property descriptor.

No rule names a declaration or a type, so a new difference of either kind that
fails a condition stays in `missingSwiftDeclarations`: a derived member whose
symbol is not exported, a stored property in a frozen type or in one whose
storage `Mirror` shows, a property the SDK stores and the replacement computes.
The size `MemoryLayout` gives for a type that is not frozen is no part of its
interface and is not compared.
A report whose list is not the one the two manifests give is left untouched.

The same command adds `swiftAvailabilityDifferences` to the report: the Swift
declarations both modules have whose availability on the target differs (an
introduction, deprecation or obsoletion version, or being unavailable).
`sdk-scan coverage` compares the text of the Swift declarations it matches and
not their availability, so these are counted nowhere else. Only the target's
own domain is compared, Mac Catalyst's before iOS's for a Mac Catalyst target.

With `--accepted-availability <file>` the command fails, with exit status 3 and
an `error:` line for each, when one of those declarations is not named in the
file: a list of declaration paths, one a line, where `#` starts a comment. A
name of the file that differs no longer is reported and does not fail.

`Scripts/check-framework-abi.sh` runs it last, when the built module has an ABI
descriptor, with `Frameworks/<Framework>/SwiftAvailabilityDifferences.txt` as
that file when the framework has one; an unlisted difference then makes the
check exit with 3.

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
