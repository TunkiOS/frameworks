"""Sorts the Swift declarations a coverage report lists as missing or changed
into those that are the same entry points written differently, each under
the rule that shows it, and those left unexplained.

SDKScan compares the two modules' symbol graphs: a declaration is listed when
the replacement's graph has no declaration with the SDK's USR, or has one whose
text differs. Two ways of writing the same thing are listed that way:

- the SDK's module is read from its textual interface, which prints the
  members the compiler derives for `Equatable` and `Hashable`; the
  replacement's is read from its binary module, whose graph leaves them out;
- a property the SDK computes prints as `{ get set }`, and one the
  replacement stores does not, although a type that is not frozen is only
  reached through its accessors.

Neither graph says whether a declaration is derived, stored or frozen. The
compiler's ABI descriptors do (`swift-api-digester -dump-sdk -abi`, and the
`.abi.json` a build writes beside its module): each rule below reads both
descriptors and the replacement's exported symbols, and a declaration that
fails any one of a rule's conditions stays in the missing list. No rule names
a declaration or a type.

SDKScan compares the text of the declarations it matches and not their
availability. `availability_differences` lists the matched declarations whose
availability on the target differs, a difference a program can see.
"""

import json

# Requirements the compiler can derive, and the protocol each belongs to.
DERIVABLE = {"==(_:_:)": "Equatable", "hash(into:)": "Hashable", "hashValue": "Hashable"}

# The report's key for each rule, and what the rule shows.
RULES = {
    "compilerDerivedSwiftMembers":
        "an Equatable or Hashable requirement the SDK's interface prints and the compiler "
        "derives here: same USR, mangled name, types and accessors in both ABI descriptors, "
        "implicit in the replacement's, the type conforming in both, and every entry point "
        "exported",
    "storedSwiftPropertiesBehindCustomMirrors":
        "a property the SDK computes and the replacement stores, in a type that is not frozen "
        "in either and is CustomReflectable in both, so that neither layout nor Mirror shows "
        "the field: same USR, mangled name, type and accessors, and every accessor and the "
        "property descriptor exported",
}


def normalized(text):
    return " ".join(text.split())


def platform_of(triple):
    """The availability domain SDKScan uses for a target triple."""
    parts = triple.split("-")
    system = parts[2].rstrip("0123456789.") if len(parts) > 2 else ""
    if system == "ios":
        return {"macabi": "maccatalyst", "simulator": "ios-simulator"}.get(parts[-1], "ios")
    return "macos" if system in ("macos", "macosx") else system


def changed(reference, candidate):
    """The SDK's Swift declarations SDKScan's coverage lists: those available
    on the target that the candidate's manifest lacks or words differently.
    Returns (reference declaration, candidate declaration or None) pairs."""
    platform = platform_of(reference["target"])

    def available(declaration):
        for item in declaration.get("availability") or []:
            domain = item["domain"].lower()
            if item.get("unavailable") and (
                    domain == platform or domain == "ios" and platform == "ios-simulator"):
                return False
        return True

    found = {}
    for declaration in candidate.get("swiftDeclarations", []):
        found.setdefault(declaration["usr"], declaration)
    pairs = []
    for declaration in reference.get("swiftDeclarations", []):
        if not available(declaration):
            continue
        other = found.get(declaration["usr"])
        if other is None or normalized(other["declaration"]) != normalized(declaration["declaration"]):
            pairs.append((declaration, other))
    return pairs


# The availability domains that apply on a platform, the most specific first.
DOMAINS = {"maccatalyst": ("maccatalyst", "ios"), "ios": ("ios",), "ios-simulator": ("ios",),
           "macos": ("macos",)}


def effective_availability(declaration, platform):
    """A declaration's availability as a program for the platform sees it:
    the entry of the platform's own domain, else of the one it inherits
    from (Mac Catalyst takes iOS's), else None."""
    items = {item["domain"].lower(): item for item in declaration.get("availability") or []}
    for domain in DOMAINS.get(platform, (platform,)):
        if domain in items:
            item = items[domain]
            return tuple(item.get(key) for key in ("introduced", "deprecated", "obsoleted",
                                                   "unavailable"))
    return None


def availability_differences(reference, candidate):
    """The paths of the SDK's Swift declarations the candidate also has, by
    USR, with another availability on the target."""
    platform = platform_of(reference["target"])
    found = {}
    for declaration in candidate.get("swiftDeclarations", []):
        found.setdefault(declaration["usr"], declaration)
    return sorted(
        declaration["path"] for declaration in reference.get("swiftDeclarations", [])
        if declaration["usr"] in found
        and effective_availability(declaration, platform)
        != effective_availability(found[declaration["usr"]], platform))


def read_accepted(path):
    """The declaration paths a list of accepted availability differences
    names: one a line, with blank lines and `#` comments left out."""
    lines = (line.split("#", 1)[0].strip() for line in path.read_text().splitlines())
    return [line for line in lines if line]


def unaccepted(differences, accepted):
    """The availability differences an accepted list does not name, and the
    names of the list that are differences no longer."""
    return sorted(set(differences) - set(accepted)), sorted(set(accepted) - set(differences))


class Descriptor:
    """The declarations of a compiler ABI descriptor, by USR, each with the
    declaration it is a member of."""

    def __init__(self, document):
        self.nodes = {}
        self.parents = {}
        self._walk(document["ABIRoot"], None)

    def _walk(self, node, parent):
        if "declKind" in node and "usr" in node:
            self.nodes.setdefault(node["usr"], node)
            self.parents.setdefault(node["usr"], parent)
            parent = node
        for child in node.get("children") or []:
            self._walk(child, parent)

    def node(self, usr):
        return self.nodes.get(usr)

    def owner(self, usr):
        return self.parents.get(usr)


def _type(node):
    """A type as a caller sees it: the declaration it names, by USR where it
    has one (an imported C type is spelled with the clang module that
    declares it, `UIKit.UIAxis` or `UIUtilities.UIAxis`, and is the same
    type), its arguments, and what a parameter adds."""
    return (node.get("kind"), node.get("usr") or node.get("name"),
            tuple(_type(child) for child in node.get("children") or []),
            node.get("hasDefaultArg", False), node.get("paramValueOwnership"),
            tuple(node.get("typeAttributes") or ()))


def _availability(node):
    return tuple(sorted((key, value) for key, value in node.items()
                        if key.startswith(("intro_", "deprecated", "obsoleted", "unavailable"))))


def accessors(node):
    return {(item.get("accessorKind"), item.get("mangledName"))
            for item in node.get("accessors") or []}


def signature(node):
    """What a program compiled against the declaration depends on, without
    how it is written: not whether it is implicit, stored or documented."""
    types = tuple(_type(child) for child in node.get("children") or []
                  if "declKind" not in child)
    return (node.get("kind"), node.get("declKind"), node.get("printedName"),
            node.get("mangledName"), node.get("static", False), node.get("genericSig"),
            node.get("throwing", False), node.get("funcSelfKind"), node.get("isLet", False),
            types, _availability(node))


def conforms(node, protocol):
    return any(item.get("printedName") == protocol for item in node.get("conformances") or [])


def frozen(node):
    return bool({"Frozen", "FixedLayout"} & set(node.get("declAttributes") or []))


def entry_points(node):
    """The symbols a program links for a function or a property."""
    if node.get("kind") == "Var":
        names = {name for _, name in accessors(node)}
        names.add(node["mangledName"] + "MV")  # the property descriptor
    else:
        names = {node["mangledName"]}
    return {"_" + name for name in names}


def derived_member(declaration, other, reference_abi, candidate_abi, exported):
    """A member the SDK's interface prints and the compiler derives here."""
    if other is not None:
        return False
    ours, theirs = candidate_abi.node(declaration["usr"]), reference_abi.node(declaration["usr"])
    if ours is None or theirs is None or not ours.get("implicit"):
        return False
    protocol = DERIVABLE.get(ours.get("printedName"))
    our_type, their_type = candidate_abi.owner(ours["usr"]), reference_abi.owner(theirs["usr"])
    if protocol is None or our_type is None or their_type is None:
        return False
    return (conforms(our_type, protocol) and conforms(their_type, protocol)
            and signature(ours) == signature(theirs) and accessors(ours) == accessors(theirs)
            and entry_points(theirs) <= exported)


def stored_behind_mirror(declaration, other, reference_abi, candidate_abi, exported):
    """A property the SDK computes, stored here where storage cannot show."""
    if other is None or normalized(declaration["declaration"]) != \
            normalized(other["declaration"]) + " { get set }":
        return False
    ours, theirs = candidate_abi.node(declaration["usr"]), reference_abi.node(declaration["usr"])
    if ours is None or theirs is None or ours.get("kind") != "Var":
        return False
    if not ours.get("hasStorage") or theirs.get("hasStorage"):
        return False
    our_type, their_type = candidate_abi.owner(ours["usr"]), reference_abi.owner(theirs["usr"])
    if our_type is None or their_type is None or frozen(our_type) or frozen(their_type):
        return False
    return (conforms(our_type, "CustomReflectable") and conforms(their_type, "CustomReflectable")
            and signature(ours) == signature(theirs) and accessors(theirs) <= accessors(ours)
            and entry_points(theirs) <= exported)


CHECKS = (("compilerDerivedSwiftMembers", derived_member),
          ("storedSwiftPropertiesBehindCustomMirrors", stored_behind_mirror))


def classify(reference, candidate, reference_abi, candidate_abi, exported):
    """Sorts the changed declarations: a dictionary from each rule's key to
    the paths it explains, and "missingSwiftDeclarations" for the rest."""
    result = {key: [] for key, _ in CHECKS}
    result["missingSwiftDeclarations"] = []
    for declaration, other in changed(reference, candidate):
        for key, check in CHECKS:
            if check(declaration, other, reference_abi, candidate_abi, exported):
                result[key].append(declaration["path"])
                break
        else:
            result["missingSwiftDeclarations"].append(declaration["path"])
    return {key: sorted(paths) for key, paths in result.items()}


def read_symbols(path):
    """The names in `nm -gU` output."""
    return {line.split()[-1] for line in path.read_text().splitlines() if line.strip()}


def rewrite_report(report_path, reference_path, candidate_path, reference_abi_path,
                   candidate_abi_path, symbols_path):
    """Moves the explained declarations of a coverage report into a list per
    rule, and adds the list of matched declarations whose availability
    differs. Returns the sorted result, or None, leaving the report as it is,
    when the report's own list is not the one these manifests give: then
    SDKScan compares differently from `changed`, and nothing is explained."""
    report = json.loads(report_path.read_text())
    reference = json.loads(reference_path.read_text())
    candidate = json.loads(candidate_path.read_text())
    listed = sorted(declaration["path"] for declaration, _ in changed(reference, candidate))
    if listed != sorted(report.get("missingSwiftDeclarations", [])):
        return None
    result = classify(reference, candidate,
                      Descriptor(json.loads(reference_abi_path.read_text())),
                      Descriptor(json.loads(candidate_abi_path.read_text())),
                      read_symbols(symbols_path))
    result["swiftAvailabilityDifferences"] = availability_differences(reference, candidate)
    report.update(result)
    report["swiftDeclarationRules"] = RULES
    report_path.write_text(json.dumps(report, indent=2, sort_keys=True))
    return result
