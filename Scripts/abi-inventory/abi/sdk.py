"""The targets the project builds for, and where the SDKs keep each
framework's headers and stubs."""

import functools
import pathlib
import subprocess


class Target:
    """One architecture on one platform, at the deployment target."""

    def __init__(self, name, arch, platform, sdk, triple):
        self.name, self.arch, self.platform = name, arch, platform
        self.sdk_name, self.triple = sdk, triple

    @property
    def stub_platform(self):
        return self.platform

    @property
    def catalyst(self):
        return self.platform == "maccatalyst"

    @property
    def sdk(self):
        return sdk_path(self.sdk_name)

    def framework_roots(self):
        """Framework directories, most specific first."""
        roots = []
        if self.catalyst:
            roots.append(self.sdk / "System/iOSSupport/System/Library/Frameworks")
        roots.append(self.sdk / "System/Library/Frameworks")
        return roots

    def clang_arguments(self):
        arguments = ["-target", self.triple, "-isysroot", str(self.sdk)]
        if self.catalyst:
            support = self.sdk / "System/iOSSupport"
            arguments += ["-isystem", str(support / "usr/include"),
                          "-iframework", str(support / "System/Library/Frameworks")]
        return arguments


def _targets():
    for arch in ("arm64", "x86_64"):
        yield Target(f"{arch}-macos", arch, "macos", "macosx", f"{arch}-apple-macos15.0")
    yield Target("arm64-ios", "arm64", "ios", "iphoneos", "arm64-apple-ios18.0")
    for arch in ("arm64", "x86_64"):
        yield Target(f"{arch}-ios-simulator", arch, "ios-simulator", "iphonesimulator",
                     f"{arch}-apple-ios18.0-simulator")
        yield Target(f"{arch}-maccatalyst", arch, "maccatalyst", "macosx",
                     f"{arch}-apple-ios18.0-macabi")


TARGETS = {target.name: target for target in _targets()}


@functools.lru_cache(maxsize=None)
def xcrun(*arguments):
    return subprocess.run(["xcrun", *arguments], check=True, text=True,
                          capture_output=True).stdout.strip()


def sdk_path(name):
    return pathlib.Path(xcrun("--sdk", name, "--show-sdk-path"))


def framework_directory(target, framework):
    """The framework's bundle in the target's SDK, including the public
    subframeworks of umbrella frameworks, or None."""
    for root in target.framework_roots():
        direct = root / f"{framework}.framework"
        if direct.is_dir():
            return direct
    for root in target.framework_roots():
        nested = sorted(root.glob(f"*.framework/Frameworks/{framework}.framework"))
        nested += sorted(root.glob(f"*.framework/Versions/A/Frameworks/{framework}.framework"))
        if nested:
            return nested[0]
    return None


def stub(directory, framework):
    for candidate in (directory / f"{framework}.tbd",
                      *sorted(directory.glob(f"Versions/*/{framework}.tbd"))):
        if candidate.exists():
            return candidate
    return None


def swift_stubs(target, framework):
    """Stubs of the separate Swift overlay libraries for a framework."""
    roots = [target.sdk / "usr/lib/swift"]
    if target.catalyst:
        roots.insert(0, target.sdk / "System/iOSSupport/usr/lib/swift")
    for root in roots:
        candidate = root / f"libswift{framework}.tbd"
        if candidate.exists():
            return [candidate]
    return []
