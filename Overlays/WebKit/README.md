# WebKit

The Swift overlay of the `WebKit` module: `WebPage`, an observable page an
app loads, reads and scripts, with its `Configuration`, the
`NavigationEvent` and `NavigationError` types, and `FrameInfo`. Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own. A `WebPage` owns a `WKWebView`: its properties (`url`,
`title`, `estimatedProgress`, `isLoading`) follow the view through
key-value observing and are reported to Observation, its loads are the
view's navigations, delivered as asynchronous sequences of
`NavigationEvent`, and `callJavaScript` runs a function body through the
view's `callAsyncJavaScript`.

It is compiled as the module `WebKit` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh WebKit <output directory>

which writes `libswiftWebKit.dylib`. It builds for macOS (x86_64 and
arm64) and for iOS (device and x86_64 simulator). `Configuration`'s
`ignoresViewportScaleLimits` only reaches the view on iOS, where the view
has the setting.

`swiftc-flags` enables the `IsolatedDefaultValues` upcoming feature.

`SwiftUI/WebView.swift` is SwiftUI's `WebView`, which hosts a page's view
and belongs to the separate `_WebKit_SwiftUI` module. `Scripts/build-overlay.sh`
only compiles `Sources`, so it is not part of this build; it is written
for iOS (`UIViewRepresentable`) and reaches the page's view through an SPI
of this module (`WebKitOverlay`).

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`WebKit.tbd`. It still lacks, in the Swift part of the module:

- most of `WebPage`'s newer API: the `load` variants for data and web
  archives, `NavigationDeciding`, `DeviceSensorAuthorization`,
  `callJavaScript` overloads for content worlds and typed results,
  find-in-page, `backingWebView`, PDF and snapshot creation, and the
  `transferRepresentation`;
- `URLSchemeHandler` and its task sequence, and the associated enum cases,
  property descriptors and protocol conformances of those types;
- Swift-side entry points on the Objective-C classes (`WKWebView.find`,
  `WKWebView.evaluateJavaScript`, `WKWebView.callAsyncJavaScript` and
  the initializers of some internal classes).
