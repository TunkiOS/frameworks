"""The USRs of declarations read from non-system headers, put in the form
clang gives the same declarations in system headers. The pairs below are what
`clang -extract-api` (Xcode 27) prints for one header found through `-F` and
through `-iframework`."""

import json
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from abi import usrs  # noqa: E402

# (through -F, through -iframework)
OBSERVED = [
    ("c:ProbeGeometry.h@T@ProbeFloat", "c:@T@ProbeFloat"),              # typedef
    ("c:ProbeGeometry.h@ProbeConstant", "c:@ProbeConstant"),            # static const
    ("c:ProbeGeometry.h@ProbeVar", "c:@ProbeVar"),                      # static variable
    ("c:ProbeGeometry.h@F@ProbeHalf", "c:@F@ProbeHalf"),                # static inline
    ("c:ProbeGeometry.h@35@macro@PROBE_MACRO", "c:@macro@PROBE_MACRO"),  # macro
    ("c:ProbeGeometry.h@84@macro@PROBE_FN", "c:@macro@PROBE_FN"),       # function-like macro
]

# The same through either: external functions, records, enums, Objective-C.
UNCHANGED = [
    "c:@F@ProbeExtern",
    "c:@SA@ProbeStruct",
    "c:@SA@ProbeStruct@FI@a",
    "c:@EA@ProbeEnum@ProbeOne",
    "c:@Ea@ProbeAnonymous@ProbeAnonymous",
    "c:objc(cs)ProbeObject",
    "c:objc(cs)ProbeObject(im)value",
    "s:5Probe5ValueV",
]


class SystemFormTests(unittest.TestCase):
    def test_file_scoped_usrs_lose_the_header(self):
        for user, system in OBSERVED:
            self.assertEqual(usrs.system_form(user), system, user)

    def test_system_usrs_are_unchanged(self):
        for usr in UNCHANGED + [system for _, system in OBSERVED]:
            self.assertEqual(usrs.system_form(usr), usr, usr)

    def test_only_the_prefix_is_rewritten(self):
        # A number after the header is a macro's offset only before `macro@`.
        self.assertEqual(usrs.system_form("c:Probe.h@T@Probe.h@x"), "c:@T@Probe.h@x")
        self.assertEqual(usrs.system_form("c:Probe.h@12@F@x"), "c:@12@F@x")

    def test_empty_usr(self):
        self.assertEqual(usrs.system_form(""), "")


class RewriteTests(unittest.TestCase):
    def manifest(self):
        return {"framework": "Probe",
                "declarations": [{"kind": "func", "name": "ProbeHalf",
                                  "usr": "c:ProbeGeometry.h@F@ProbeHalf"},
                                 {"kind": "class", "name": "ProbeObject",
                                  "usr": "c:objc(cs)ProbeObject"},
                                 {"kind": "macro", "name": "PROBE_MACRO",
                                  "usr": "c:ProbeGeometry.h@35@macro@PROBE_MACRO"}],
                "swiftDeclarations": [{"path": "ProbeHalf", "usr": "c:ProbeGeometry.h@F@ProbeHalf"}]}

    def test_rewrites_c_declarations_and_counts_them(self):
        value = self.manifest()
        self.assertEqual(usrs.rewrite(value), 2)
        self.assertEqual([d["usr"] for d in value["declarations"]],
                         ["c:@F@ProbeHalf", "c:objc(cs)ProbeObject", "c:@macro@PROBE_MACRO"])

    def test_leaves_swift_declarations(self):
        value = self.manifest()
        usrs.rewrite(value)
        self.assertEqual(value["swiftDeclarations"][0]["usr"], "c:ProbeGeometry.h@F@ProbeHalf")

    def test_rewriting_twice_changes_nothing_more(self):
        value = self.manifest()
        usrs.rewrite(value)
        self.assertEqual(usrs.rewrite(value), 0)

    def test_manifest_without_declarations(self):
        self.assertEqual(usrs.rewrite({"framework": "Probe"}), 0)

    def test_rewrite_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory) / "Probe.json"
            path.write_text(json.dumps(self.manifest()))
            self.assertEqual(usrs.rewrite_file(path), 2)
            self.assertEqual(json.loads(path.read_text())["declarations"][0]["usr"],
                             "c:@F@ProbeHalf")
            text = path.read_text()
            self.assertEqual(usrs.rewrite_file(path), 0)
            self.assertEqual(path.read_text(), text)


if __name__ == "__main__":
    unittest.main()
