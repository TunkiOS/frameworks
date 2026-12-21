"""The stub reader, on a stub written for the test."""

import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from abi import tbd  # noqa: E402

STUB = """--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64e-macos, arm64e-maccatalyst ]
install-name:    '/System/Library/Frameworks/Sample.framework/Versions/A/Sample'
reexported-libraries:
  - targets:         [ arm64e-macos ]
    libraries:       [ '/usr/lib/libsample.dylib' ]
exports:
  - targets:         [ x86_64-macos, arm64e-macos ]
    symbols:         [ _SampleStart, '$ld$hide$os10.4$_SampleStart',
                       '_$s6Sample5ValueV5countSivg' ]
    objc-classes:    [ SMPThing ]
    objc-ivars:      [ SMPThing._count ]
    thread-local-symbols: [ _SampleSlot ]
  - targets:         [ x86_64-macos ]
    weak-symbols:    [ _SampleOld ]
...
"""


class StubTests(unittest.TestCase):
    def test_exports_of_one_architecture(self):
        [library] = tbd.parse(STUB, "arm64", "macos")
        self.assertEqual(library["install_name"],
                         "/System/Library/Frameworks/Sample.framework/Versions/A/Sample")
        self.assertEqual(library["reexports"], ["/usr/lib/libsample.dylib"])
        self.assertEqual(library["exports"], {
            "_SampleStart": "symbol", "_$s6Sample5ValueV5countSivg": "symbol",
            "_OBJC_CLASS_$_SMPThing": "class", "_OBJC_METACLASS_$_SMPThing": "class",
            "_OBJC_IVAR_$_SMPThing._count": "ivar", "_SampleSlot": "tls"})

    def test_other_architecture_has_its_own_exports(self):
        [library] = tbd.parse(STUB, "x86_64", "macos")
        self.assertEqual(library["exports"]["_SampleOld"], "weak")
        self.assertEqual(library["reexports"], [])

    def test_absent_target(self):
        self.assertEqual(tbd.parse(STUB, "arm64", "ios"), [])


if __name__ == "__main__":
    unittest.main()
