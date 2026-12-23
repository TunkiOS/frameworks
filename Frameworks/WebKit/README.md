# WebKit

Web views and what programs set up for them, for 64-bit macOS. There is no engine: nothing here reads HTML, runs scripts or
draws a page, so every load ends in a failure that the view's delegate hears of.

## What is here

- `WebKitPrivate`: what a load goes through, which schemes are native, which site a host belongs to, which cookies go with a
  request, and the checks of rule lists. It builds and is tested on Linux.
- `WKWebView`: its configuration, looks and loading state, with observers told of each change. A load asks the navigation delegate,
  starts, and fails: with `NSURLErrorNotConnectedToInternet`, with `NSURLErrorUnsupportedURL` for a scheme that nobody handles, or
  with `NSURLErrorCancelled` when it is stopped.
- `WKWebViewConfiguration`, `WKPreferences` and the other settings, with their defaults, copies and archives.
- `WKUserContentController`, scripts and content worlds, which keep what programs add.
- `WKContentRuleListStore`, which checks lists of rules and keeps them in files.
- `WKWebsiteDataStore` and `WKHTTPCookieStore`: cookies, in memory or on disk, and the records of the sites they are from.
- `WKDownload`, which gets files with `NSURLSession`.
- Loading HTML as an attributed string, with AppKit's reader.
- 52 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports WebKitLegacy, as the system's does.

## What is not

- An engine. Scripts, snapshots, PDF and web archives give `WKErrorUnknown`, finding text finds nothing, and there is no
  history. A scheme handler is kept, but isn't asked for anything.
- What an engine would make: script messages, frames other than the main one, form details, script handles, node snapshots,
  window features and the calls of `WKUIDelegate`.
- Web extensions: their classes in `Sources/Placeholders.m` stop the program when a method is called.
- The classes of WebKitLegacy (`WebView`, `WebFrame` and the DOM), which are in a library of their own.
- The domains that sites register under are known by their usual names below countries (`co.uk`), not by the public suffix list.
- A download asks for its destination when the file is there, not when its response is. Its placeholder files aren't made.
- A view that is stopped before a load starts isn't loading any more. Apple's still says that it is.
- Function-like macros: `WEBKIT_AVAILABLE_MAC`, `WEBKIT_CLASS_AVAILABLE_MAC`, `WEBKIT_CLASS_DEPRECATED_MAC`, `WEBKIT_DEPRECATED_MAC`, `WEBKIT_ENUM_AVAILABLE_MAC`, `WEBKIT_ENUM_DEPRECATED_MAC`, `WK_SWIFT_ASYNC`, `WK_SWIFT_ASYNC_NAME`, `WK_SWIFT_ASYNC_THROWS_ON_FALSE`.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `+[NSObject webScriptNameForKey:]`, `+[NSObject webScriptNameForSelector:]`, `-[NSObject finalizeForWebScript]`, `-[NSObject invokeDefaultMethodWithArguments:]`, `-[NSObject invokeUndefinedMethodFromWebScript:withArguments:]`, `-[NSObject objectForWebScript]`, `-[NSObject webFrame]`, `-[NSObject webPlugInContainerLoadRequest:inFrame:]`, `-[NSObject webPlugInContainerSelectionColor]`, `-[NSObject webPlugInContainerShowStatus:]`, `-[NSObject webPlugInDestroy]`, `-[NSObject webPlugInInitialize]` and 7 more.
- Declarations the SDK's stub does not export are declared only: `DOMAbstractView`, `DOMAttr`, `DOMBlob`, `DOMCDATASection`, `DOMCSSCharsetRule`, `DOMCSSFontFaceRule`, `DOMCSSImportRule`, `DOMCSSMediaRule`, `DOMCSSPageRule`, `DOMCSSPrimitiveValue`, `DOMCSSRule`, `DOMCSSRuleList` and 158 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
swift test --filter WebKitPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh WebKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh WebKit .build/scaffolds/WebKit
Scripts/check-scaffold.py WebKit
```
