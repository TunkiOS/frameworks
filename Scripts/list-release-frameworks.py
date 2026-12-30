#!/usr/bin/env python3
"""Lists the frameworks a release has, one per line.

They are the ones the Macs' "Frameworks" jobs put with the overlays: every
folder of Frameworks with a BuildsForEachTarget or a BuildsAlone file, the
ones those jobs build by name, and what each is built with: its private
module (Frameworks/<Name>/Private, as <Name>Private) and the frameworks its
Dependencies files name, and theirs.

usage: list-release-frameworks.py
"""
import glob, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Built by name in .github/workflows/build.yml.
NAMED = ('Combine', 'CoreBluetooth', 'CoreGraphics', 'CoreMIDI', 'CoreText', 'CoreWLAN', 'HIToolbox', 'MobileDevice',
         'MobileWiFi', 'QTKit', 'VideoToolbox')


def source(name):
    """The folder a framework is built from; a private module's is its framework's Private."""
    private = os.path.join(ROOT, 'Frameworks', name[:-len('Private')], 'Private')
    if name.endswith('Private') and os.path.isdir(private):
        return private
    return os.path.join(ROOT, 'Frameworks', name)


def main():
    if len(sys.argv) != 1:
        sys.exit(__doc__.strip())
    pending = list(NAMED)
    for marker in ('BuildsForEachTarget', 'BuildsAlone'):
        pending += [os.path.basename(os.path.dirname(p)) for p in glob.glob(os.path.join(ROOT, 'Frameworks', '*', marker))]
    found = set()
    while pending:
        name = pending.pop()
        if name in found or not os.path.isdir(source(name)):
            continue
        found.add(name)
        if os.path.isdir(os.path.join(source(name), 'Private')):
            pending.append(name + 'Private')
        dependencies = os.path.join(source(name), 'Dependencies')
        if os.path.exists(dependencies):
            with open(dependencies) as f:
                pending += [line.strip() for line in f if line.strip() and not line.startswith('#')]
    print('\n'.join(sorted(found)))


if __name__ == '__main__':
    main()
