# WebKit

The public C and Objective-C interface of WebKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 221 headers, with the declarations the SDK fixes.
- Placeholders for 43 classes and 0 functions (`Sources/Placeholders.m`).
- 52 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports WebKitLegacy, as the system's does.

## What is not

- Function-like macros: `WEBKIT_AVAILABLE_MAC`, `WEBKIT_CLASS_AVAILABLE_MAC`, `WEBKIT_CLASS_DEPRECATED_MAC`, `WEBKIT_DEPRECATED_MAC`, `WEBKIT_ENUM_AVAILABLE_MAC`, `WEBKIT_ENUM_DEPRECATED_MAC`, `WK_SWIFT_ASYNC`, `WK_SWIFT_ASYNC_NAME`, `WK_SWIFT_ASYNC_THROWS_ON_FALSE`.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `+[NSObject webScriptNameForKey:]`, `+[NSObject webScriptNameForSelector:]`, `-[NSObject finalizeForWebScript]`, `-[NSObject invokeDefaultMethodWithArguments:]`, `-[NSObject invokeUndefinedMethodFromWebScript:withArguments:]`, `-[NSObject objectForWebScript]`, `-[NSObject webFrame]`, `-[NSObject webPlugInContainerLoadRequest:inFrame:]`, `-[NSObject webPlugInContainerSelectionColor]`, `-[NSObject webPlugInContainerShowStatus:]`, `-[NSObject webPlugInDestroy]`, `-[NSObject webPlugInInitialize]` and 7 more.
- Declarations the SDK's stub does not export are declared only: `DOMAbstractView`, `DOMAttr`, `DOMBlob`, `DOMCDATASection`, `DOMCSSCharsetRule`, `DOMCSSFontFaceRule`, `DOMCSSImportRule`, `DOMCSSMediaRule`, `DOMCSSPageRule`, `DOMCSSPrimitiveValue`, `DOMCSSRule`, `DOMCSSRuleList` and 158 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh WebKit .build/scaffolds/WebKit
Scripts/check-scaffold.py WebKit
```
