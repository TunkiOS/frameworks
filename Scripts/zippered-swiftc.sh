#!/bin/bash
# SwiftPM invokes this compiler for both the target and its host-side tools.
# Only Catalyst invocations receive the additional macOS target variant.
set -eu
compiler=${FRAMEWORK_SWIFTC:?}
variant=${FRAMEWORK_SWIFT_TARGET_VARIANT:?}
previous=
for argument in "$@"; do
    if [ "$previous" = -target ]; then
        case $argument in
            *-macabi) exec "$compiler" "$@" -target-variant "$variant" ;;
        esac
    fi
    previous=$argument
done
exec "$compiler" "$@"
