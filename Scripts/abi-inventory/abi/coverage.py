"""Splits a framework's exports into documented and not, and compares what
this repository builds with what the SDK declares and exports."""

import subprocess

from . import declarations, sdk, swift


def declared_symbols(manifests):
    """Every symbol some public header of any scanned framework declares."""
    found = set()
    for manifest in manifests:
        for key, entry in manifest.get("declarations", {}).items():
            found.update(declarations.symbols_of(key, entry))
    return found


def classify(manifest, declared):
    """The exports as four sorted lists: documented C and Objective-C names,
    public Swift names, Swift names no public declaration accounts for, and
    other names no header declares."""
    manglings = set(manifest.get("swift") or ())
    result = {"documented": [], "swift": [], "swift_other": [], "undocumented": []}
    for symbol in sorted(manifest.get("exports", {})):
        if symbol in declared:
            result["documented"].append(symbol)
        elif symbol.startswith(swift.PREFIXES):
            key = "swift" if swift.is_public(symbol, manglings) else "swift_other"
            result[key].append(symbol)
        else:
            result["undocumented"].append(symbol)
    return result


def candidate_declarations(root, framework, target_name):
    """The declarations this repository's own headers make, or None when the
    framework has no headers here."""
    include = root / "Frameworks" / framework / "include"
    headers = include / framework
    if not headers.is_dir():
        return None
    arguments = sdk.TARGETS[target_name].clang_arguments() + ["-I", str(include)]
    found, errors = declarations.scan(framework, declarations.headers_in(headers), arguments,
                                      [headers])
    return {"declarations": found, "errors": errors}


def binary_symbols(binary, arch):
    """The names a built library defines and exports."""
    output = subprocess.run(["xcrun", "nm", "-arch", arch, "-gUj", str(binary)],
                            check=True, text=True, capture_output=True).stdout
    return {line.strip() for line in output.splitlines() if line.startswith("_")}


def compare_declarations(expected, candidate):
    missing = sorted(key for key in expected if key not in candidate)
    different = sorted(key for key in expected
                       if key in candidate and candidate[key] != expected[key])
    return missing, different
