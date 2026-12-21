"""The header scanner, on a header written for the test. Needs Xcode."""

import pathlib
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from abi import declarations, sdk  # noqa: E402

HEADER = """#import <objc/NSObject.h>
typedef struct { char tag; long count; } SMPRecord;
typedef enum : int { SMPModeOff, SMPModeOn = 4 } SMPMode;
extern int SMPGlobal;
void SMPStart(int);
static inline void SMPInline(void) {}
@protocol SMPDelegate <NSObject>
@required
- (void)begin;
@optional
- (void)end:(int)code;
@end
__attribute__((objc_root_class))
@interface SMPThing
@property (nonatomic, readonly, getter=isReady) _Bool ready;
+ (instancetype)thing;
- (void)start __attribute__((unavailable));
@end
"""


@unittest.skipUnless(shutil.which("xcrun"), "needs Xcode")
class ScanTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with tempfile.TemporaryDirectory() as directory:
            include = pathlib.Path(directory)
            (include / "Sample").mkdir()
            (include / "Sample/Sample.h").write_text(HEADER)
            arguments = sdk.TARGETS["arm64-macos"].clang_arguments() + ["-I", str(include)]
            cls.found, cls.errors = declarations.scan("Sample", ["Sample.h"], arguments,
                                                      [include / "Sample"])

    def test_no_errors(self):
        self.assertEqual(self.errors, [])

    def test_layout_and_values(self):
        self.assertEqual(self.found["struct SMPRecord"]["size"], 16)
        self.assertEqual(self.found["struct SMPRecord"]["fields"], [["tag", 0], ["count", 64]])
        self.assertEqual(self.found["enumerator SMPModeOn"], {"kind": "enumerator",
                                                             "value": 4, "size": 4})

    def test_symbols(self):
        self.assertEqual(self.found["function SMPStart"]["symbol"], "_SMPStart")
        self.assertIn("data SMPGlobal", self.found)
        self.assertNotIn("function SMPInline", self.found)

    def test_selectors(self):
        self.assertFalse(self.found["method -[<SMPDelegate> begin]"]["optional"])
        self.assertTrue(self.found["method -[<SMPDelegate> end:]"]["optional"])
        self.assertEqual(self.found["property -[SMPThing ready]"]["getter"], "isReady")
        self.assertIn("method +[SMPThing thing]", self.found)
        self.assertNotIn("method -[SMPThing start]", self.found)


if __name__ == "__main__":
    unittest.main()
