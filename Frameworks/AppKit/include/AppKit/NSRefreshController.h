#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class NSColor;
@class NSAttributedString;

/// Pull to refresh for a scroll view: shows that a refresh runs and sends its action when one
/// begins.
API_AVAILABLE(macos(27.0))
NS_SWIFT_UI_ACTOR
@interface NSRefreshController : NSObject
/// Whether a refresh is running.
@property (readonly) BOOL isRefreshing;
/// The colour of the progress shown.
@property (nullable, strong) NSColor *tintColor API_UNAVAILABLE(macCatalyst);
/// Text shown with the progress.
@property (nullable, copy) NSAttributedString *attributedTitle;
/// The object the action goes to; not retained.
@property (nullable, weak) id target;
/// The message sent when the user starts a refresh.
@property (nullable) SEL action;
/// Shows that a refresh runs.
- (void)beginRefreshing;
/// Shows that the refresh is over.
- (void)endRefreshing;
@end

NS_ASSUME_NONNULL_END
