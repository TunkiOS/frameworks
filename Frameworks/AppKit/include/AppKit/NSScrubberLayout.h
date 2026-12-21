#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The object that places a scrubber's items; subclasses do the placing.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberLayout : NSObject
/// A layout for no scrubber yet.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Marks the placing as out of date, to be worked out again.
- (void)invalidateLayout;
@end

/// A layout that puts items one after another in a row.
API_AVAILABLE(macos(10.12.2)) NS_SWIFT_UI_ACTOR
@interface NSScrubberFlowLayout : NSScrubberLayout
/// The gap between items; none unless set.
@property CGFloat itemSpacing;
/// The size of each item; 50 by 30 unless set.
@property NSSize itemSize;
@end

NS_ASSUME_NONNULL_END
