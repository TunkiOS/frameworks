#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// What shows a text finder's find bar: it is given the bar's view and told when to show it.
@protocol NSTextFinderBarContainer <NSObject>
@required
/// The find bar's view, which the container places and owns.
@property (nullable, strong) NSView *findBarView;
/// Whether the container shows the find bar.
@property (getter=isFindBarVisible) BOOL findBarVisible;
/// The find bar's height changed; the container places it again.
- (void)findBarViewDidChangeHeight;
@optional
/// The view the find bar sits above.
- (nullable NSView *)contentView;
@end

NS_ASSUME_NONNULL_END
