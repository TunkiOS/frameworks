#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class UIView;

NS_ASSUME_NONNULL_BEGIN

/// Something a popover can point at, such as a view, a layout guide or a bar item.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@protocol UIPopoverPresentationControllerSourceItem <NSObject>

/// The item's frame in the reference view's coordinates; the null rectangle
/// when it has none there.
- (CGRect)frameInView:(UIView *)referenceView API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

@end

NS_ASSUME_NONNULL_END
