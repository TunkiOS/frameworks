#import <Foundation/Foundation.h>
#import <AppKit/NSStatusItem.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A bar of status items, such as the one at the right of the menu bar.
@interface NSStatusBar : NSObject

/// The menu bar's status bar.
@property (class, strong, readonly) NSStatusBar *systemStatusBar;
/// Makes an item of the length at the end of the bar.
- (NSStatusItem *)statusItemWithLength:(CGFloat)length;
/// Takes the item out of the bar.
- (void)removeStatusItem:(NSStatusItem *)item NS_SWIFT_NAME(removeStatusItem(_:));
/// Whether the bar runs top to bottom; never here.
@property (getter=isVertical, readonly) BOOL vertical;
/// The bar's height, which is its items' height.
@property (readonly) CGFloat thickness;

@end

NS_ASSUME_NONNULL_END
