# NewsKit

NewsKit is a private, Swift-only framework of Mac Catalyst and iOS. On Mac
Catalyst the system installs it as
`/System/iOSSupport/System/Library/PrivateFrameworks/NewsKit.framework/Versions/A/NewsKit`.
The Weather app links it to show news stories next to the forecast. There is
no SDK header, `.swiftinterface` or `.tbd` for it.

## Behavior

There is no news service here, so what NewsKit does is this project's own
choice, not Apple's:

- `NewsService.shared.storeFrontID` is empty.
- `fetchArticles(for:)` returns no stories for no identifiers, without going
  to the network, and throws `NSURLErrorResourceUnavailable` in
  `NSURLErrorDomain` for any identifier.
- `NewsArticle`, `NewsChannel` and `NewsChannelLogoCollection` are plain
  values. Their `Codable` forms use the property names as keys.
  `NewsChannelLogoCollection.url(for:)` is always nil.
- `NewsArticleView` is a `UIViewControllerRepresentable` whose
  `NewsArticleViewController` shows an empty view. `showArticle(with:)` does
  nothing. A build for macOS, which the Linux jobs make, has the controller
  without `NewsArticleView`: the SwiftUI of macOS has no view for a UIKit
  view controller.

The framework imports the SDK's UIKit and SwiftUI (`UsesSDKFrameworks`). The
`PrivateFramework` file gives it its install name in PrivateFrameworks.

## How it was checked

The exported symbol names of the system's NewsKit were listed with
`dyld_info -exports` on macOS 27.0.1 (26A434). Every symbol this build
exports is among them. The Weather app imports 26 NewsKit and NewsFeed
symbols (`dyld_info -imports`), and this build exports every one.

```sh
Scripts/build-implemented-framework.sh NewsKit .build/news
otool -D .build/news/NewsKit.framework/NewsKit
Scripts/test-implemented-framework.sh NewsKit
```

## Missing symbols

These exports of the system's framework are not implemented. The Weather app
does not import them.

- `NewsChannelTheme`, with its `foregroundColor` and `backgroundColor`, its
  `Codable` and `Equatable` conformances, and `NewsChannel.theme`.
- `NewsArticleThumbnail`, a SwiftUI view with `init(article:)`, `article` and
  `body`.
- `NewsChannel.LogoTheme`, a second enum with the same cases as
  `NewsChannelLogoCollection.LogoTheme`.
- `NewsKitVersionNumber` and `NewsKitVersionString`.
