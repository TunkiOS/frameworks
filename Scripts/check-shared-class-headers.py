#!/usr/bin/env python3
"""Checks that AppKit, UIKit and the frameworks under them declare the classes they share alike.

A class AppKit and UIKit share is implemented once, in a framework under both (UIFoundation,
CollectionViewCore, CoreAutoLayout), and declared three times: in that framework's headers, which its
implementation is checked against, and in AppKit's and UIKit's public headers, which programs and the two
frameworks' own sources are compiled against. Nothing but this check ties the three together. For every class
a lower framework's headers declare, it reads the members AppKit's headers (as a macOS program sees them)
and UIKit's (as a Mac Catalyst program does) declare, with clang, and requires that

- a member both a kit and the lower framework declare has the same type encoding in both, and
- a member a kit declares in the class's own @interface is declared by the lower framework too. Members a
  kit declares in a category that the lower framework does not have are the kit's own to implement; they are
  counted, not checked.

A difference that is meant is listed in the lower framework's Tests/HeaderDifferences.txt, one to a line as
"<kit> <class> <selector>" ("*" for a class the kit does not declare at all), after a comment that says why.
A line that no longer names a difference is a problem too.

Usage: Scripts/check-shared-class-headers.py [--list]
  --list also prints every member compared, with its encoding.
"""
import concurrent.futures
import json
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KITS = {
    "AppKit": "macos15.0",
    "UIKit": "ios18.0-macabi",
}


def run(arguments, **options):
    return subprocess.run(arguments, capture_output=True, text=True, **options)


def lower_frameworks():
    """The private frameworks that AppKit and UIKit both re-export."""
    names = None
    for kit in KITS:
        with open(os.path.join(ROOT, "Frameworks", kit, "Reexports")) as file:
            listed = {line.strip() for line in file if line.strip()}
        names = listed if names is None else names & listed
    return sorted(name for name in names if os.path.exists(os.path.join(ROOT, "Frameworks", name, "PrivateFramework")))


def declared_classes(framework):
    """The classes a framework's headers declare an @interface for (not a category, not a forward name)."""
    folder = os.path.join(ROOT, "Frameworks", framework, "include", framework)
    found = set()
    for name in sorted(os.listdir(folder)):
        if name.endswith(".h"):
            with open(os.path.join(folder, name)) as file:
                found.update(re.findall(r"^@interface\s+(\w+)\s*(?:<[^>]*>)?\s*:", file.read(), re.M))
    return sorted(found)


class HeaderSet:
    """One framework's headers as a program for one target sees them."""

    def __init__(self, framework, target, sdk, scratch):
        self.framework = framework
        self.target = target
        self.scratch = scratch
        self.flags = ["-target", f"{os.uname().machine}-apple-{target}", "-isysroot", sdk, "-fobjc-arc", "-w",
                      "-I", os.path.join(ROOT, "Frameworks", framework, "include")]
        if target.endswith("macabi"):
            support = os.path.join(sdk, "System", "iOSSupport")
            self.flags += ["-isystem", os.path.join(support, "usr", "include"),
                           "-iframework", os.path.join(support, "System", "Library", "Frameworks")]
        self.source = os.path.join(scratch, f"{framework}-{target}.m")
        with open(self.source, "w") as file:
            file.write(f"#import <{framework}/{framework}.h>\n")

    def dump(self, pattern):
        """The declarations whose qualified name contains a pattern, as clang's JSON."""
        result = run(["xcrun", "clang", *self.flags, "-fsyntax-only", "-Xclang", "-ast-dump=json",
                      "-Xclang", f"-ast-dump-filter={pattern}", self.source])
        if result.returncode != 0:
            sys.exit(f"{self.framework}'s headers do not compile for {self.target}:\n{result.stderr}")
        decoder, text, position, found = json.JSONDecoder(), result.stdout, 0, []
        while True:
            while position < len(text) and text[position].isspace():
                position += 1
            if position >= len(text):
                return found
            declaration, position = decoder.raw_decode(text, position)
            found.append(declaration)

    def members(self, name):
        """A class's members: {"-selector": ([return type, parameter types...], declared in the @interface)}."""
        own = set()
        for declaration in self.dump(name):
            if declaration.get("kind") == "ObjCInterfaceDecl" and declaration.get("name") == name:
                for inner in declaration.get("inner", []):
                    own.update(self.selectors(inner))
        members = {}
        for declaration in self.dump(name + "::"):
            for selector, types in self.selectors(declaration).items():
                members[selector] = (types, selector in own)
        return members

    @staticmethod
    def selectors(declaration):
        """The methods a declaration stands for, each with its return and parameter types."""
        kind = declaration.get("kind")
        if kind == "ObjCMethodDecl":
            sign = "-" if declaration.get("instance") else "+"
            parameters = [HeaderSet.written(inner["type"]) for inner in declaration.get("inner", []) if inner.get("kind") == "ParmVarDecl"]
            return {sign + declaration["name"]: [HeaderSet.written(declaration["returnType"]), *parameters]}
        if kind == "ObjCPropertyDecl":
            sign = "+" if declaration.get("class") else "-"
            name, kept = declaration["name"], HeaderSet.written(declaration["type"])
            getter = declaration.get("getter", {}).get("name", name)
            found = {sign + getter: [kept]}
            if not declaration.get("readonly"):
                setter = declaration.get("setter", {}).get("name", f"set{name[:1].upper()}{name[1:]}:")
                found[sign + setter] = ["void", kept]
            return found
        return {}

    @staticmethod
    def written(kept):
        """A type's text: with its typedefs and the macros of its attributes taken away, where clang gives that."""
        return kept.get("desugaredQualType", kept["qualType"])

    def encodings(self, types):
        """The Objective-C type encoding of each type, by a program compiled with these headers."""
        types = sorted(types)
        stand_ins = []
        program = os.path.join(self.scratch, f"{self.framework}-{self.target}-encodings")
        while True:
            lines = [f"#import <{self.framework}/{self.framework}.h>", "#include <stdio.h>"]
            # A class's type parameters are names only inside its @interface; outside they stand for objects.
            lines += [f"typedef id {name};" for name in stand_ins]
            lines.append("int main(void) {")
            lines += [f'    puts(@encode({self.spelled(kept)}));' for kept in types]
            lines += ["    return 0;", "}"]
            with open(program + ".m", "w") as file:
                file.write("\n".join(lines) + "\n")
            result = run(["xcrun", "clang", *self.flags, program + ".m", "-o", program])
            if result.returncode == 0:
                break
            unknown = sorted(set(re.findall(r"(?:unknown type name|use of undeclared identifier|no type or protocol named) '(\w+)'", result.stderr)) - set(stand_ins))
            if not unknown:
                sys.exit(f"the types of {self.framework}'s members do not compile for {self.target}:\n{result.stderr}")
            stand_ins += unknown
        output = run([program]).stdout.split("\n")
        return dict(zip(types, output))

    @staticmethod
    def spelled(kept):
        """A type as @encode takes it: without the marks that are not part of a type outside a declaration."""
        kept = re.sub(r"\b(_Nonnull|_Nullable|_Null_unspecified|__kindof|__strong|__weak|__unsafe_unretained)\b", "", kept)
        return re.sub(r"\binstancetype\b", "id", kept).strip()


def main():
    listing = "--list" in sys.argv[1:]
    sdk = run(["xcrun", "--sdk", "macosx", "--show-sdk-path"]).stdout.strip()
    problems, compared, own_members, differences = [], 0, 0, []
    meant, met = set(), set()
    for lower in lower_frameworks():
        path = os.path.join(ROOT, "Frameworks", lower, "Tests", "HeaderDifferences.txt")
        if os.path.exists(path):
            with open(path) as file:
                meant.update(tuple(line.split()) for line in file if line.strip() and not line.startswith("#"))
    with tempfile.TemporaryDirectory() as scratch, concurrent.futures.ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as pool:
        work = []
        for lower in lower_frameworks():
            classes = declared_classes(lower)
            for kit, target in KITS.items():
                sets = (HeaderSet(kit, target, sdk, scratch), HeaderSet(lower, target, sdk, scratch))
                for name in classes:
                    work.append((lower, kit, name, sets, [pool.submit(one.members, name) for one in sets]))
        # The encodings of every type a header set names, in one program for each set.
        wanted = {}
        for lower, kit, name, sets, futures in work:
            for one, future in zip(sets, futures):
                for types, _ in future.result().values():
                    wanted.setdefault((one.framework, one.target), (one, set()))[1].update(types)
        encoded = {key: one.encodings(types) for key, (one, types) in wanted.items()}
        for lower, kit, name, sets, futures in work:
            (kit_set, lower_set), (kit_members, lower_members) = sets, [future.result() for future in futures]

            def encoding(one, types):
                return " ".join(encoded[(one.framework, one.target)][kept] for kept in types)
            if not kit_members:
                differences.append(((kit, name, "*"), f"{kit}'s headers declare nothing of {name}, which {lower} holds for it"))
            for selector, (types, in_interface) in sorted(kit_members.items()):
                if selector not in lower_members:
                    if in_interface:
                        differences.append(((kit, name, selector), f"{kit} declares {selector} in {name}'s @interface, and {lower}'s headers do not declare it"))
                    else:
                        own_members += 1
                    continue
                compared += 1
                ours, theirs = encoding(kit_set, types), encoding(lower_set, lower_members[selector][0])
                if listing:
                    print(f"{kit}\t{name}\t{selector}\t{ours}")
                if ours != theirs:
                    differences.append(((kit, name, selector), f"{kit} declares {selector} of {name} as {ours!r}, and {lower} as {theirs!r}"))
    for key, text in differences:
        if key in meant:
            met.add(key)
        else:
            problems.append(text)
    problems += [f"{' '.join(key)} is listed as a difference and is none" for key in sorted(meant - met)]
    for problem in problems:
        print(problem)
    print(f"{compared} members compared, {own_members} that a kit adds in categories of its own, {len(met)} differences that are meant, {len(problems)} problems")
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
