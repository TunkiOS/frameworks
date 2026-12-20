# Carbon

The macOS 64-bit Carbon umbrella exports its version data symbols and
reexports ApplicationServices, CommonPanels, HIToolbox, Help, ImageCapture,
Ink, OpenScripting, SecurityHI and SpeechRecognition, matching the current
SDK's Carbon install-name graph. The SDK's CoreServices and
ApplicationServices headers provide the umbrella's foundational C types.

HIToolbox's standalone event implementation uses Graphite. The other
subframeworks in the reexport list still require independent implementations.
Their SDK link interfaces preserve the load-command relationships while
those native ports are in development.

Carbon's SDK is available on macOS only. The 32-bit-only Toolbox APIs from
Perry's legacy Carbon provider are outside this module's 64-bit ABI baseline.

## Current SDK inventory

The macOS 27.3 SDK was scanned for arm64 macOS 15 deployment. The table counts
unique public-looking C exports (without an additional leading underscore),
function and variable names in the target's headers, and the intersection.
Perry source matches include its Carbon export list and AppKit's C bridges;
these matches are coverage leads, not proof of working implementations.

| Framework | Public C exports | Header functions and variables | Exported header names | Perry source matches |
| --- | ---: | ---: | ---: | ---: |
| Carbon | 2 | 0 | 0 | 0 |
| CommonPanels | 43 | 43 | 43 | 2 |
| HIToolbox | 913 | 532 | 241 | 185 |
| Help | 23 | 6 | 6 | 2 |
| ImageCapture | 58 | 0 | 0 | 0 |
| Ink | 22 | 0 | 0 | 0 |
| OpenScripting | 117 | 69 | 69 | 45 |
| SecurityHI | 26 | 26 | 26 | 0 |
| SpeechRecognition | 95 | 42 | 42 | 39 |

The initial HIToolbox event and handler module defines 44 C entry points,
41 of which intersect the SDK's exported header names. Its remaining public
interfaces need to be checked against SDK declarations and documentation.
ImageCapture and Ink have no public headers in this SDK, so their exported
symbols need documentation-based classification. Carbon's two version exports
are supplied by the native umbrella. ApplicationServices and the underlying
CoreServices APIs belong to their own framework surfaces.
