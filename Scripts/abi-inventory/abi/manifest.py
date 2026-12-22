"""One framework's expected ABI for one target, read from the SDK."""

import json
import os

from . import declarations, sdk, swift, tbd


def stub_libraries(target, framework, directory):
    """The stub documents that make up a framework: its own, and the Swift
    overlay library where the overlay is separate."""
    paths = []
    if directory is not None:
        found = sdk.stub(directory, framework)
        if found:
            paths.append(found)
    paths += sdk.swift_stubs(target, framework)
    libraries = []
    for path in paths:
        parsed = tbd.parse(path.read_text(errors="replace"), target.arch, target.platform)
        if parsed:
            libraries += with_private_parts(parsed)
    return libraries


def with_private_parts(parsed):
    """A stub's own library and the private ones it re-exports, whose names
    are part of the framework's interface. Stubs inline them after their own;
    a public library it re-exports is a framework with its own manifest."""
    inlined = {library["install_name"]: library for library in parsed}
    found, queue = [parsed[0]], list(parsed[0]["reexports"])
    seen = {parsed[0]["install_name"]}
    while queue:
        name = queue.pop(0)
        if name in seen or not ("/PrivateFrameworks/" in name or "/SubFrameworks/" in name):
            continue
        seen.add(name)
        library = inlined.get(name)
        if library:
            found.append(library)
            queue += library["reexports"]
    return found


def inner_libraries(target, framework, directory):
    """The libraries a framework keeps inside itself and re-exports, as OpenGL does with libGL. Programs bind to their symbols through the framework."""
    found, seen = [], set()
    own = sdk.stub(directory, framework)
    documents = tbd.parse(own.read_text(errors="replace"), target.arch, target.platform) if own else []
    inlined = {library["install_name"]: library for library in documents}
    queue = documents[:1]
    while queue:
        for name in queue.pop(0)["reexports"]:
            if name in seen or not name.endswith(".dylib") or not name.rpartition(".framework/")[0].endswith(f"/{framework}"):
                continue
            seen.add(name)
            if name in inlined:
                found.append(inlined[name])
                queue.append(inlined[name])
                continue
            path = (target.sdk / name.lstrip("/")).with_suffix(".tbd")
            parsed = tbd.parse(path.read_text(errors="replace"), target.arch, target.platform)[:1] if path.exists() else []
            found += parsed
            queue += parsed
    return found


def build(framework, target_name, include_swift=True):
    """The manifest, or one marked unavailable when the SDK does not offer
    the framework to the target."""
    target = sdk.TARGETS[target_name]
    directory = sdk.framework_directory(target, framework)
    libraries = stub_libraries(target, framework, directory)
    manifest = {"framework": framework, "target": target_name, "available": bool(libraries)}
    if not libraries:
        return manifest
    exports = {}
    for library in libraries:
        exports.update(library["exports"])
    manifest.update(
        install_names=[library["install_name"] for library in libraries],
        reexports=sorted({name for library in libraries for name in library["reexports"]}),
        exports=exports, declarations={}, errors=[], swift=None)
    headers = directory / "Headers" if directory is not None else None
    if headers is not None and headers.is_dir():
        arguments = target.clang_arguments()
        parent = directory.parent
        if parent != target.sdk / "System/Library/Frameworks":
            arguments += ["-F", str(parent)]
        found, errors = declarations.scan(framework, declarations.headers_in(headers),
                                          arguments, [headers])
        manifest.update(declarations=found, errors=errors)
    if include_swift and any(name.startswith(swift.PREFIXES) for name in exports):
        manglings = swift.public_manglings(target, framework)
        manifest["swift"] = None if manglings is None else sorted(manglings)
    return manifest


def path_for(output, framework, target_name):
    return output / "sdk" / target_name / f"{framework}.json"


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(f".{os.getpid()}.tmp")
    temporary.write_text(json.dumps(value, indent=1, sort_keys=True) + "\n")
    temporary.replace(path)


def read(path):
    return json.loads(path.read_text())
