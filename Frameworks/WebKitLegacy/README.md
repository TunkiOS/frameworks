# WebKitLegacy

The web views from before `WKWebView`, for 64-bit macOS. The library is inside WebKit's framework, which has its headers and
re-exports it. There is no engine: nothing here reads HTML, runs scripts or draws a page, so every load fails.

## What is here

- `WebKitLegacyPrivate`: the back-forward list, the pages of a history by day, the steps of the text size, and which types a view
  shows. It is plain Swift.
- `WebPreferences`, with their defaults, the user's defaults they are saved in, and their archives.
- `WebHistory` and `WebHistoryItem`, with the notifications and the format of the file, and `WebBackForwardList`.
- `WebArchive` and `WebResource`, with the format of web archives.
- `WebView`, `WebFrame`, `WebFrameView` and `WebDataSource`: the settings and loading state of a view. A load asks the policy
  delegate, starts, and fails with `NSURLErrorNotConnectedToInternet`, or with `NSURLErrorCancelled` when it is stopped. For a scheme
  that nobody handles, the policy delegate gets `WebKitErrorCannotShowURL`.
- `WebUndefined`, and a `WebScriptObject` for the window, which holds the values that programs give it.
- Members that programs call and no header declares: the standard user agent, views for schemes, callbacks that wait, the size of
  pages, the delegate for forms, and two preferences, which aren't saved.
- 46 constants, with the values the system's library holds (`Sources/Constants.m`).

## What is not

- An engine. No page is ever there, so scripts give nothing, finding text finds nothing, and there is nothing to edit, print or go
  back to.
- The DOM: its classes in `Sources/Placeholders.m` stop the program when a method is called. Nothing here makes objects of them.
- While a view loads its first page, Apple's frame has a data source for the empty page it shows. Here it has none.
- `WebHistory` gives an error for a file it can't read. Apple's gives none.
- `WebBackForwardList` gives items by index even if it isn't a view's. Apple's gives none then.
- The library's exports that no public header declares, such as `WebHTMLView` and `WebInspector`.

## Checking

```sh
swift test --filter WebKitLegacyPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh WebKitLegacy
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh WebKitLegacy .build/scaffolds/WebKitLegacy
```
