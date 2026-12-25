"""The rules that sort a coverage report's Swift declarations. The manifests
and ABI descriptors below are cut down from what SDKScan and
`swift-api-digester -dump-sdk -abi` (Xcode 27) write for a module read from
its textual interface, the reference, and from its binary module, the
candidate."""

import copy
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from abi import swiftdecls  # noqa: E402

STATE = "s:6Sample5StateV"
HASH_VALUE = "s:6Sample5StateV9hashValueSivp"
EQUALS = "s:6Sample5StateV2eeoiySbAC_ACtFZ"
HASH_INTO = "s:6Sample5StateV4hash4intoys6HasherVz_tF"
IS_ON = "s:6Sample5StateV4isOnSbvp"
AXIS = "s:6Sample5StateV4axisSo6UIAxisVvp"


def named(name, usr=None, **more):
    node = {"kind": "TypeNominal", "name": name, "printedName": more.pop("printed", name)}
    if usr:
        node["usr"] = usr
    return {**node, **more}


def accessor(kind, usr, implicit=False):
    node = {"kind": "Accessor", "declKind": "Accessor", "accessorKind": kind,
            "usr": usr, "mangledName": "$s" + usr[2:]}
    return {**node, "implicit": True} if implicit else node


def variable(usr, name, type_node, kinds, *, stored=False, implicit=False):
    stem = usr[:-1]
    letters = {"get": "g", "set": "s", "_modify": "M"}
    node = {"kind": "Var", "declKind": "Var", "name": name, "printedName": name, "usr": usr,
            "mangledName": "$s" + usr[2:], "children": [type_node],
            "accessors": [accessor(kind, stem + letters[kind], stored or implicit) for kind in kinds]}
    if stored:
        node.update(hasStorage=True, declAttributes=["HasStorage", "AccessControl"])
    if implicit:
        node["implicit"] = True
    return node


def function(usr, printed, types, *, static=False, implicit=False):
    node = {"kind": "Function", "declKind": "Func", "name": printed.split("(")[0],
            "printedName": printed, "usr": usr, "mangledName": "$s" + usr[2:],
            "children": types, "funcSelfKind": "NonMutating"}
    if static:
        node["static"] = True
    if implicit:
        node["implicit"] = True
    return node


def members(candidate):
    """The members of Sample.State: in the reference all written out and
    computed, in the candidate derived and stored."""
    state, boolean = named("State", STATE, printed="Sample.State"), named("Bool", "s:Sb")
    module = "UIKit" if candidate else "UIUtilities"
    return [
        variable(HASH_VALUE, "hashValue", named("Int", "s:Si"), ["get"], implicit=candidate),
        function(EQUALS, "==(_:_:)", [boolean, state, state], static=True, implicit=candidate),
        function(HASH_INTO, "hash(into:)",
                 [named("Void"), named("Hasher", "s:s6HasherV", paramValueOwnership="InOut")],
                 implicit=candidate),
        variable(IS_ON, "isOn", boolean, ["get", "set", "_modify"], stored=candidate),
        variable(AXIS, "axis", named("UIAxis", "c:@E@UIAxis", printed=module + ".UIAxis"),
                 ["get", "set", "_modify"], stored=candidate),
    ]


def descriptor(candidate):
    conformances = [{"kind": "Conformance", "name": name, "printedName": name}
                    for name in ("Equatable", "Hashable", "CustomReflectable")]
    state = {"kind": "TypeDecl", "declKind": "Struct", "name": "State", "printedName": "State",
             "usr": STATE, "mangledName": "$s6Sample5StateV", "declAttributes": ["Available"],
             "conformances": conformances, "children": members(candidate)}
    return {"ABIRoot": {"kind": "Root", "name": "Sample", "printedName": "Sample",
                        "children": [state]}}


def declaration(path, usr, text, kind="property", **more):
    return {"kind": kind, "path": path, "usr": usr, "declaration": text, **more}


def reference_manifest():
    return {"framework": "Sample", "target": "arm64-apple-ios18.0-macabi", "swiftDeclarations": [
        declaration("State", STATE, "struct State", "struct"),
        declaration("State.hashValue", HASH_VALUE, "var hashValue: Int { get }"),
        declaration("State.==(_:_:)", EQUALS, "static func == (a: State, b: State) -> Bool", "func.op"),
        declaration("State.hash(into:)", HASH_INTO, "func hash(into hasher: inout Hasher)", "method"),
        declaration("State.isOn", IS_ON, "var isOn: Bool { get set }"),
        declaration("State.axis", AXIS, "var axis: UIAxis { get set }"),
    ]}


def candidate_manifest():
    return {"framework": "Sample", "target": "arm64-apple-ios18.0-macabi", "swiftDeclarations": [
        declaration("State", STATE, "struct State", "struct"),
        declaration("State.isOn", IS_ON, "var isOn: Bool"),
        declaration("State.axis", AXIS, "var axis: UIAxis"),
    ]}


def exports():
    names = {"_$s" + usr[2:] for usr in (EQUALS, HASH_INTO)}
    for usr, letters in ((HASH_VALUE, "g"), (IS_ON, "gsM"), (AXIS, "gsM")):
        names |= {"_$s" + usr[2:-1] + letter for letter in letters}
        names.add("_$s" + usr[2:] + "MV")
    return names


DERIVED = "compilerDerivedSwiftMembers"
STORED = "storedSwiftPropertiesBehindCustomMirrors"
MISSING = "missingSwiftDeclarations"


class Case(unittest.TestCase):
    def setUp(self):
        self.reference, self.candidate = reference_manifest(), candidate_manifest()
        self.reference_abi, self.candidate_abi = descriptor(False), descriptor(True)
        self.exported = exports()

    def sort(self):
        return swiftdecls.classify(self.reference, self.candidate,
                                   swiftdecls.Descriptor(self.reference_abi),
                                   swiftdecls.Descriptor(self.candidate_abi), self.exported)

    @staticmethod
    def state(document):
        return document["ABIRoot"]["children"][0]

    def member(self, document, usr):
        return next(node for node in self.state(document)["children"] if node["usr"] == usr)


class DerivedMemberTests(Case):
    def test_derived_requirements_with_their_entry_points_are_explained(self):
        self.assertEqual(self.sort()[DERIVED],
                         ["State.==(_:_:)", "State.hash(into:)", "State.hashValue"])

    def test_a_member_whose_entry_point_is_not_exported_stays_missing(self):
        self.exported.discard("_$s" + EQUALS[2:])
        result = self.sort()
        self.assertEqual(result[MISSING], ["State.==(_:_:)"])
        self.assertNotIn("State.==(_:_:)", result[DERIVED])

    def test_a_property_without_its_descriptor_stays_missing(self):
        self.exported.discard("_$s" + HASH_VALUE[2:] + "MV")
        self.assertEqual(self.sort()[MISSING], ["State.hashValue"])

    def test_a_member_the_candidate_does_not_have_stays_missing(self):
        self.state(self.candidate_abi)["children"].remove(self.member(self.candidate_abi, HASH_INTO))
        self.assertEqual(self.sort()[MISSING], ["State.hash(into:)"])

    def test_a_member_written_out_but_not_public_stays_missing(self):
        # Absent from the candidate's graph without being derived: an
        # internal declaration that happens to have the SDK's name.
        del self.member(self.candidate_abi, HASH_INTO)["implicit"]
        self.assertEqual(self.sort()[MISSING], ["State.hash(into:)"])

    def test_a_type_that_does_not_conform_here_stays_missing(self):
        conformances = self.state(self.candidate_abi)["conformances"]
        conformances[:] = [item for item in conformances if item["name"] != "Hashable"]
        self.assertEqual(self.sort()[MISSING], ["State.hash(into:)", "State.hashValue"])

    def test_a_member_of_another_signature_stays_missing(self):
        self.member(self.candidate_abi, HASH_INTO)["children"][1]["usr"] = "s:6Sample6HasherV"
        self.assertEqual(self.sort()[MISSING], ["State.hash(into:)"])

    def test_a_member_of_another_availability_stays_missing(self):
        self.member(self.reference_abi, HASH_INTO)["intro_iOS"] = "17.0"
        self.assertEqual(self.sort()[MISSING], ["State.hash(into:)"])

    def test_other_implicit_members_are_not_covered(self):
        usr = "s:6Sample5StateV6encode2toys7Encoder_p_tKF"
        self.reference["swiftDeclarations"].append(
            declaration("State.encode(to:)", usr, "func encode(to encoder: any Encoder) throws", "method"))
        for document, implicit in ((self.reference_abi, False), (self.candidate_abi, True)):
            self.state(document)["children"].append(
                function(usr, "encode(to:)", [named("Void")], implicit=implicit))
        self.exported.add("_$s" + usr[2:])
        self.assertEqual(self.sort()[MISSING], ["State.encode(to:)"])


class StoredPropertyTests(Case):
    def test_a_stored_property_behind_a_custom_mirror_is_explained(self):
        self.assertEqual(self.sort()[STORED], ["State.axis", "State.isOn"])
        self.assertEqual(self.sort()[MISSING], [])

    def test_an_imported_type_is_the_same_under_either_module_name(self):
        types = [self.member(document, AXIS)["children"][0]["printedName"]
                 for document in (self.reference_abi, self.candidate_abi)]
        self.assertEqual(types, ["UIUtilities.UIAxis", "UIKit.UIAxis"])
        self.assertIn("State.axis", self.sort()[STORED])

    def test_a_frozen_type_is_not_covered(self):
        for side in ("reference_abi", "candidate_abi"):
            with self.subTest(side=side):
                self.setUp()
                self.state(getattr(self, side))["declAttributes"].append("Frozen")
                self.assertEqual(self.sort()[MISSING], ["State.axis", "State.isOn"])

    def test_a_type_reflection_walks_is_not_covered(self):
        conformances = self.state(self.candidate_abi)["conformances"]
        conformances[:] = [item for item in conformances if item["name"] != "CustomReflectable"]
        self.assertEqual(self.sort()[MISSING], ["State.axis", "State.isOn"])

    def test_a_property_without_an_accessor_symbol_stays_changed(self):
        self.exported.discard("_$s" + IS_ON[2:-1] + "s")
        self.assertEqual(self.sort()[MISSING], ["State.isOn"])

    def test_a_property_without_its_descriptor_stays_changed(self):
        self.exported.discard("_$s" + IS_ON[2:] + "MV")
        self.assertEqual(self.sort()[MISSING], ["State.isOn"])

    def test_a_property_of_another_type_stays_changed(self):
        self.candidate["swiftDeclarations"][1]["declaration"] = "var isOn: Int"
        self.assertEqual(self.sort()[MISSING], ["State.isOn"])

    def test_a_read_only_property_stays_changed(self):
        self.reference["swiftDeclarations"][4]["declaration"] = "var isOn: Bool { get }"
        self.assertEqual(self.sort()[MISSING], ["State.isOn"])

    def test_the_reverse_is_not_covered(self):
        # The SDK stores it and the candidate computes it: reflection of the
        # SDK's type may show the field.
        self.reference["swiftDeclarations"][4]["declaration"] = "var isOn: Bool"
        self.candidate["swiftDeclarations"][1]["declaration"] = "var isOn: Bool { get set }"
        self.reference_abi, self.candidate_abi = self.candidate_abi, self.reference_abi
        self.assertIn("State.isOn", self.sort()[MISSING])

    def test_a_property_both_compute_but_word_differently_stays_changed(self):
        del self.member(self.candidate_abi, IS_ON)["hasStorage"]
        self.assertEqual(self.sort()[MISSING], ["State.isOn"])


class ChangedTests(unittest.TestCase):
    def test_platform_of_a_triple(self):
        for triple, platform in (("arm64-apple-ios18.0-macabi", "maccatalyst"),
                                 ("arm64-apple-ios18.0", "ios"),
                                 ("arm64-apple-ios18.0-simulator", "ios-simulator"),
                                 ("arm64-apple-macos15.0", "macos")):
            self.assertEqual(swiftdecls.platform_of(triple), platform)

    def test_declarations_unavailable_on_the_target_are_not_listed(self):
        reference, candidate = reference_manifest(), candidate_manifest()
        reference["swiftDeclarations"][1]["availability"] = [
            {"domain": "macCatalyst", "unavailable": True}]
        reference["swiftDeclarations"][2]["availability"] = [
            {"domain": "tvOS", "unavailable": True}, {"domain": "iOS", "introduced": "14.0"}]
        paths = [item["path"] for item, _ in swiftdecls.changed(reference, candidate)]
        self.assertEqual(paths, ["State.==(_:_:)", "State.hash(into:)", "State.isOn", "State.axis"])

    def test_spacing_alone_is_no_change(self):
        reference, candidate = reference_manifest(), candidate_manifest()
        reference["swiftDeclarations"] = [declaration("State", STATE, "struct  State\n", "struct")]
        self.assertEqual(swiftdecls.changed(reference, candidate), [])


class AvailabilityTests(unittest.TestCase):
    def differences(self, theirs, ours, target="arm64-apple-ios18.0-macabi"):
        reference, candidate = reference_manifest(), candidate_manifest()
        reference["target"] = candidate["target"] = target
        if theirs is not None:
            reference["swiftDeclarations"][4]["availability"] = theirs
        if ours is not None:
            candidate["swiftDeclarations"][1]["availability"] = ours
        return swiftdecls.availability_differences(reference, candidate)

    def test_the_same_availability_is_no_difference(self):
        items = [{"domain": "iOS", "introduced": "14.0"}, {"domain": "watchOS", "unavailable": True}]
        self.assertEqual(self.differences(items, list(reversed(items))), [])
        self.assertEqual(self.differences(None, None), [])

    def test_a_later_introduction_is_a_difference(self):
        self.assertEqual(self.differences([{"domain": "iOS", "introduced": "14.0"}],
                                          [{"domain": "iOS", "introduced": "16.0"}]), ["State.isOn"])

    def test_a_missing_availability_is_a_difference(self):
        self.assertEqual(self.differences([{"domain": "iOS", "introduced": "14.0"}], None),
                         ["State.isOn"])

    def test_a_missing_deprecation_is_a_difference(self):
        self.assertEqual(self.differences([{"domain": "iOS", "introduced": "14.0", "deprecated": "18.0"}],
                                          [{"domain": "iOS", "introduced": "14.0"}]), ["State.isOn"])

    def test_another_platforms_availability_is_not_compared(self):
        theirs = [{"domain": "iOS", "introduced": "14.0"}, {"domain": "tvOS", "unavailable": True}]
        ours = [{"domain": "iOS", "introduced": "14.0"}, {"domain": "tvOS", "introduced": "14.0"}]
        self.assertEqual(self.differences(theirs, ours), [])

    def test_mac_catalyst_takes_its_own_entry_before_ios(self):
        theirs = [{"domain": "iOS", "unavailable": True}, {"domain": "macCatalyst", "introduced": "14.0"}]
        ours = [{"domain": "macCatalyst", "introduced": "14.0"}]
        self.assertEqual(self.differences(theirs, ours), [])
        self.assertEqual(self.differences(theirs, ours, "arm64-apple-ios18.0"), ["State.isOn"])

    def test_declarations_the_candidate_lacks_are_not_listed_here(self):
        reference, candidate = reference_manifest(), candidate_manifest()
        reference["swiftDeclarations"][1]["availability"] = [{"domain": "iOS", "introduced": "14.0"}]
        self.assertEqual(swiftdecls.availability_differences(reference, candidate), [])


class AcceptedAvailabilityTests(unittest.TestCase):
    COMMAND = pathlib.Path(__file__).resolve().parents[1] / "abi-inventory.py"

    def test_a_list_is_read_without_its_comments_and_blank_lines(self):
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory) / "accepted.txt"
            path.write_text("# Known.\n\nState.isOn\n  State.init(top:leading:)  # made by Swift\n")
            self.assertEqual(swiftdecls.read_accepted(path), ["State.isOn", "State.init(top:leading:)"])

    def test_a_difference_off_the_list_is_new_and_a_listed_one_that_is_gone_is_stale(self):
        self.assertEqual(swiftdecls.unaccepted(["A.b", "C.d"], ["A.b", "C.d"]), ([], []))
        self.assertEqual(swiftdecls.unaccepted(["A.b", "C.d"], ["A.b"]), (["C.d"], []))
        self.assertEqual(swiftdecls.unaccepted(["A.b"], ["A.b", "C.d"]), ([], ["C.d"]))
        self.assertEqual(swiftdecls.unaccepted(["A.b"], []), (["A.b"], []))

    def run_command(self, accepted):
        """The command's exit status and messages for a module whose
        `State.isOn` is introduced later than the SDK's, with a list."""
        reference, candidate = reference_manifest(), candidate_manifest()
        reference["target"] = candidate["target"] = "arm64-apple-ios18.0-macabi"
        reference["swiftDeclarations"][4]["availability"] = [{"domain": "iOS", "introduced": "14.0"}]
        candidate["swiftDeclarations"][1]["availability"] = [{"domain": "iOS", "introduced": "16.0"}]
        with tempfile.TemporaryDirectory() as directory:
            folder = pathlib.Path(directory)
            listed = [declaration["path"] for declaration, _ in swiftdecls.changed(reference, candidate)]
            files = {"report.json": {"framework": "Sample", "missingSwiftDeclarations": listed},
                     "reference.json": reference, "candidate.json": candidate,
                     "reference.abi.json": descriptor(False), "candidate.abi.json": descriptor(True)}
            for name, value in files.items():
                (folder / name).write_text(json.dumps(value))
            (folder / "symbols").write_text(
                "".join(f"0000000000001000 T {name}\n" for name in sorted(exports())))
            arguments = [sys.executable, str(self.COMMAND), "swift-declarations", str(folder / "report.json"),
                         "--reference", str(folder / "reference.json"),
                         "--candidate", str(folder / "candidate.json"),
                         "--reference-abi", str(folder / "reference.abi.json"),
                         "--candidate-abi", str(folder / "candidate.abi.json"),
                         "--symbols", str(folder / "symbols")]
            if accepted is not None:
                (folder / "accepted.txt").write_text(accepted)
                arguments += ["--accepted-availability", str(folder / "accepted.txt")]
            done = subprocess.run(arguments, capture_output=True, text=True)
            report = json.loads((folder / "report.json").read_text())
        self.assertEqual(report["swiftAvailabilityDifferences"], ["State.isOn"])
        return done.returncode, done.stderr

    def test_the_command_fails_for_a_difference_the_list_does_not_name(self):
        status, messages = self.run_command("# Nothing is known to differ.\n")
        self.assertEqual(status, 3)
        self.assertIn("error: State.isOn: availability differs", messages)

    def test_the_command_passes_when_the_list_names_every_difference(self):
        status, messages = self.run_command("State.isOn\n")
        self.assertEqual(status, 0)
        self.assertNotIn("error:", messages)

    def test_the_command_passes_and_says_which_listed_names_differ_no_longer(self):
        status, messages = self.run_command("State.isOn\nState.axis\n")
        self.assertEqual(status, 0)
        self.assertIn("State.axis has the SDK's availability now", messages)

    def test_the_command_only_counts_the_differences_without_a_list(self):
        status, messages = self.run_command(None)
        self.assertEqual(status, 0)
        self.assertIn("1 Swift declarations with another availability", messages)


class ReportTests(unittest.TestCase):
    def write(self, directory, name, value):
        path = pathlib.Path(directory) / name
        path.write_text(value if isinstance(value, str) else json.dumps(value))
        return path

    def paths(self, directory, listed):
        report = {"framework": "Sample", "missingSwiftDeclarations": listed}
        return (self.write(directory, "report.json", report),
                self.write(directory, "reference.json", reference_manifest()),
                self.write(directory, "candidate.json", candidate_manifest()),
                self.write(directory, "reference.abi.json", descriptor(False)),
                self.write(directory, "candidate.abi.json", descriptor(True)),
                self.write(directory, "symbols",
                           "".join(f"0000000000001000 T {name}\n" for name in sorted(exports()))))

    def test_explained_declarations_leave_the_missing_list(self):
        listed = ["State.==(_:_:)", "State.axis", "State.hash(into:)", "State.hashValue", "State.isOn"]
        with tempfile.TemporaryDirectory() as directory:
            paths = self.paths(directory, listed)
            result = swiftdecls.rewrite_report(*paths)
            report = json.loads(paths[0].read_text())
        self.assertEqual(result[MISSING], [])
        self.assertEqual(report[MISSING], [])
        self.assertEqual(report[DERIVED], ["State.==(_:_:)", "State.hash(into:)", "State.hashValue"])
        self.assertEqual(report[STORED], ["State.axis", "State.isOn"])
        self.assertEqual(set(report["swiftDeclarationRules"]), {DERIVED, STORED})
        self.assertEqual(report["swiftAvailabilityDifferences"], [])
        self.assertEqual(report["framework"], "Sample")

    def test_a_report_with_another_list_is_left_alone(self):
        with tempfile.TemporaryDirectory() as directory:
            paths = self.paths(directory, ["State.isOn", "Other.value"])
            before = paths[0].read_text()
            self.assertIsNone(swiftdecls.rewrite_report(*paths))
            self.assertEqual(paths[0].read_text(), before)


class SignatureTests(unittest.TestCase):
    def test_how_a_declaration_is_written_is_not_part_of_it(self):
        written = swiftdecls.Descriptor(descriptor(False)).node(IS_ON)
        stored = swiftdecls.Descriptor(descriptor(True)).node(IS_ON)
        self.assertEqual(swiftdecls.signature(written), swiftdecls.signature(stored))

    def test_a_default_argument_is_part_of_it(self):
        plain = function(HASH_INTO, "hash(into:)", [named("Void"), named("Hasher", "s:s6HasherV")])
        defaulted = copy.deepcopy(plain)
        defaulted["children"][1]["hasDefaultArg"] = True
        self.assertNotEqual(swiftdecls.signature(plain), swiftdecls.signature(defaulted))

    def test_generic_arguments_are_part_of_a_type(self):
        optional = named("Optional", "s:Sq", children=[named("Int", "s:Si")])
        other = named("Optional", "s:Sq", children=[named("Bool", "s:Sb")])
        first = variable(IS_ON, "isOn", optional, ["get"])
        second = variable(IS_ON, "isOn", other, ["get"])
        self.assertNotEqual(swiftdecls.signature(first), swiftdecls.signature(second))


if __name__ == "__main__":
    unittest.main()
