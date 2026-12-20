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
