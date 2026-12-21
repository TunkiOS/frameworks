"""Classification and comparison, on hand-written manifests."""

import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from abi import coverage, declarations, manifest, swift  # noqa: E402


class SwiftTests(unittest.TestCase):
    PUBLIC = {"6Sample5ValueV", "6Sample5ValueV5countSivp", "6Sample5ValueVACycfc"}

    def test_members_and_metadata_of_public_declarations(self):
        for symbol in ("_$s6Sample5ValueVMa", "_$s6Sample5ValueVN", "_$s6Sample5ValueV5countSivg",
                       "_$s6Sample5ValueV5countSivgTj", "_$s6Sample5ValueVACycfC"):
            self.assertTrue(swift.is_public(symbol, self.PUBLIC), symbol)

    def test_members_the_interface_does_not_declare(self):
        self.assertFalse(swift.is_public("_$s6Sample5ValueV6secretSivg", self.PUBLIC))


class PrivatePartTests(unittest.TestCase):
    def test_private_reexports_belong_to_the_framework(self):
        def library(name, *reexports):
            return {"install_name": name, "reexports": list(reexports), "exports": {}}
        core = "/System/Library/PrivateFrameworks/Core.framework/Core"
        other = "/System/Library/Frameworks/Other.framework/Other"
        parts = manifest.with_private_parts([
            library("/System/Library/Frameworks/Sample.framework/Sample", core, other),
            library(core), library(other)])
        self.assertEqual([part["install_name"] for part in parts][1:], [core])


class CoverageTests(unittest.TestCase):
    MANIFEST = {
        "exports": {"_OBJC_CLASS_$_SMPThing": "class", "_SampleStart": "symbol",
                    "_SampleHidden": "symbol", "_$s6Sample5ValueVN": "symbol"},
        "swift": ["6Sample5ValueV"],
        "declarations": {
            "class SMPThing": {"kind": "class"},
            "function SampleStart": {"kind": "function", "symbol": "_SampleStart"},
        },
    }

    def test_classification(self):
        declared = coverage.declared_symbols([self.MANIFEST])
        result = coverage.classify(self.MANIFEST, declared)
        self.assertEqual(result["documented"], ["_OBJC_CLASS_$_SMPThing", "_SampleStart"])
        self.assertEqual(result["swift"], ["_$s6Sample5ValueVN"])
        self.assertEqual(result["undocumented"], ["_SampleHidden"])

    def test_missing_and_different_declarations(self):
        expected = {"a": {"encoding": "v16@0:8"}, "b": {"encoding": "@16@0:8"}}
        missing, different = coverage.compare_declarations(expected,
                                                           {"b": {"encoding": "q16@0:8"}})
        self.assertEqual((missing, different), (["a"], ["b"]))

    def test_protocols_need_no_symbol(self):
        self.assertEqual(declarations.symbols_of("protocol P", {"kind": "protocol"}), [])


if __name__ == "__main__":
    unittest.main()
