# DeveloperToolsSupport

The Swift overlay of the `DeveloperToolsSupport` module: the framework
Xcode's tools use within apps. It provides the design-time value functions
(`__designTimeBoolean`, `__designTimeFloat`, `__designTimeInteger`,
`__designTimeString`, `__designTimeApplyIncrementalValues`), which return
their fallbacks; the library types (`LibraryItem`, `LibraryItem.Category`,
`LibraryContentBuilder`, `LibraryContentProvider`); the preview types
(`Preview`, `PreviewTrait` and its view traits, `PreviewLayout`,
`PreviewRegistry`, `PreviewUnavailable`, `PreviewBodyBuilder`,
`PreviewMacroBodyBuilder`, `PreviewArguments`), which only describe a
preview and never make one at run time; and the asset catalog resources
`ColorResource` and `ImageResource`, which keep their name and bundle. The
name and bundle are SPI (`@_spi(Resources)`) for the UI frameworks that
draw them. The declarations are the module's public API and binary
interface; the bodies are this project's own, and are small, since the
framework does nothing at run time beyond holding values.

It is compiled as the module `DeveloperToolsSupport` over the SDK's
framework, and has no support files:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh DeveloperToolsSupport <output directory>

which writes `libswiftDeveloperToolsSupport.dylib`, installed as
`/usr/lib/swift/libswiftDeveloperToolsSupport.dylib`. It builds for macOS
(x86_64 and arm64), iOS and the iOS simulator.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`DeveloperToolsSupport.tbd`. What it still lacks (about 340 symbols):

- the playground API: `_Playground` and `_PlaygroundRegistry`;
- the preview source and grouping types: `PreviewSource`,
  `DefaultPreviewSource`, `PreviewSourceContentCategory`,
  `PreviewSourceContentDomain`, `PreviewGroupMetadata`, `PreviewGroupIndex`;
- the camera and orientation API: `PreviewCamera`, `PreviewCameraBuilder`,
  `PreviewInterfaceOrientation`, `PreviewTrait.camera(_:)` and the
  three-dimensional `fixedLayout(width:height:depth:)`;
- the argument builders `PreviewArgumentsBuilder` and
  `PreviewSectionArgumentsBuilder`, `PreviewTraitProtocol`, `previewImage`;
- `NamedResource` and the `reference` property of `ColorResource` and
  `ImageResource`;
- the builders' newer entry points and `Preview.source`;
- the `__designTimeString` overload for `OSLogMessage`, which needs the
  `os` overlay.
