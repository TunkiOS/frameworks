#!/bin/bash
# Fails when a framework built here lacks a symbol that this repository's SwiftUICore binds from it. SwiftUICore is
# linked to the system's names for the frameworks under it, private ones too, and the loader stops a program at the
# first that is missing. What it binds is listed for each framework in Frameworks/SwiftUICore/Tests/ABI, since the
# frameworks aren't all built where SwiftUICore is: Scripts/test-swiftuicore.sh fails when SwiftUICore binds what the
# lists don't have, and the tests of each framework run this.
#
# Usage: Scripts/check-swiftuicore-symbols.sh <Name> <the framework's library> [<architecture>]
#   Nothing is checked for a framework that has no list.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 2 ] || { echo "usage: $0 <Name> <library> [<architecture>]" >&2; exit 1; }
list=Frameworks/SwiftUICore/Tests/ABI/$1-symbols.txt
[ -f "$list" ] || exit 0
exported=$(darwin_nm "${3:-$(uname -m)}" -gU "$2" | awk '{ print $NF }' | sort -u)
[ -n "$exported" ] || { echo "$2 exports nothing" >&2; exit 1; }
missing=$(grep -v '^#' "$list" | sort -u | comm -23 - <(printf '%s\n' "$exported"))
[ -z "$missing" ] || { echo "$1 does not export what SwiftUICore binds from it:" >&2; echo "$missing" >&2; exit 1; }
