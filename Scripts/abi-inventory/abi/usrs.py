"""Puts the clang USRs in a replacement framework's SDKScan manifest in the
form the same declarations have in the SDK.

clang spells the USR of a declaration with internal linkage (a `static`
function or variable, `static inline` included), of a typedef and of a macro
with the header's file name in front when the header is not a system header:
`c:UIGeometry.h@F@UIEdgeInsetsMake` and not `c:@F@UIEdgeInsetsMake`, and for a
macro also its offset in the file, `c:UIKit.h@154@macro@NAME` and not
`c:@macro@NAME`. The SDK's headers are system headers; a replacement read
through `-F` is not, so its copies of these declarations would not match the
SDK's by USR, and the coverage report would list them as missing.
"""

import json
import re

# The header's file name and, before a macro, the macro's offset in it.
_FILE_SCOPE = re.compile(r"^c:[^@]+\.h@(?:\d+@(?=macro@))?")


def system_form(usr):
    """The USR as clang spells it for the same declaration in a system
    header. Other USRs are returned unchanged."""
    return _FILE_SCOPE.sub("c:@", usr, count=1)


def rewrite(manifest):
    """Rewrites the C declarations' USRs in an SDKScan manifest in place and
    returns how many changed. Swift declarations are left alone: their USRs
    do not depend on the header."""
    changed = 0
    for declaration in manifest.get("declarations", []):
        usr = declaration.get("usr")
        if not usr:
            continue
        rewritten = system_form(usr)
        if rewritten != usr:
            declaration["usr"] = rewritten
            changed += 1
    return changed


def rewrite_file(path):
    """Rewrites one manifest file, keeping SDKScan's layout, and returns the
    count of USRs changed. A file with nothing to change is not written."""
    manifest = json.loads(path.read_text())
    changed = rewrite(manifest)
    if changed:
        path.write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    return changed
