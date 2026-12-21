"""Matches Swift exports to the public declarations of a module, using the
symbol graph the Swift compiler extracts from the SDK."""

import json
import pathlib
import re
import subprocess
import tempfile

from . import sdk

PREFIXES = ("_$s", "_$S", "_$e")
# Endings a symbol adds to the mangling of the declaration it belongs to:
# thunks, accessors, and the metadata records of a type.
_ENDINGS = ("Tj", "Tq", "Tu", "TjTu", "TqTu", "N", "Mn", "Ma", "Mm", "Mo", "Mp", "Mu",
            "MXM", "Ml", "Mr", "WV", "Wvd")
_ACCESSORS = ("g", "s", "M", "r", "x", "y")


def public_manglings(target, framework):
    """Manglings, without the `s:` prefix, of the module's public symbols.
    None when the module has no Swift interface for the target."""
    with tempfile.TemporaryDirectory(prefix="abi-swift-") as directory:
        arguments = ["xcrun", "swift", "symbolgraph-extract", "-module-name", framework,
                     "-target", target.triple, "-sdk", str(target.sdk),
                     "-output-dir", directory, "-minimum-access-level", "public",
                     "-skip-synthesized-members"]
        for root in target.framework_roots():
            arguments += ["-F", str(root)]
        if target.catalyst:
            support = target.sdk / "System/iOSSupport/usr"
            arguments += ["-I", str(support / "lib/swift"), "-Xcc", "-isystem",
                          "-Xcc", str(support / "include")]
        if subprocess.run(arguments, capture_output=True).returncode != 0:
            return None
        found = set()
        for graph in pathlib.Path(directory).glob("*.symbols.json"):
            for symbol in json.loads(graph.read_text())["symbols"]:
                precise = symbol["identifier"]["precise"].split("::")[0]
                if precise.startswith("s:"):
                    found.add(precise[2:])
        return found


def _stems(body):
    yield body
    for ending in _ENDINGS:
        if body.endswith(ending):
            yield body[:-len(ending)]


def is_public(symbol, manglings):
    """Whether a Swift export belongs to one of the public declarations."""
    body = re.sub(r"^_\$[sSe]", "", symbol)
    for stem in _stems(body):
        if stem in manglings:
            return True
        # Property and subscript accessors: the declaration ends in "p".
        if stem[-1:] in _ACCESSORS and stem[:-1] + "p" in manglings:
            return True
        if stem.endswith("vpZ") or stem[-2:-1] + stem[-1:] in ("gZ", "sZ", "MZ"):
            if stem[:-2] + "pZ" in manglings:
                return True
        # An allocating initializer beside the declared initializing one.
        if stem.endswith("fC") and stem[:-1] + "c" in manglings:
            return True
    return False
