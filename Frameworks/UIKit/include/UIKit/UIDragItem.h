#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIDragPreview;

/// One thing being dragged: the provider of its data, an object for the
/// application's own use, and how to draw it.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDragItem : NSObject
/// An item whose data comes from the provider.
- (instancetype)initWithItemProvider:(NSItemProvider *)itemProvider NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// Where the item's data comes from.
@property (nonatomic, readonly) __kindof NSItemProvider *itemProvider;
/// An object that only the dragging application sees; nil at first.
@property (nonatomic, strong, nullable) id localObject;
/// Makes the preview drawn for the item once it leaves its source; nil for
/// the lifted preview.
@property (nonatomic, copy, nullable) UIDragPreview * _Nullable (^previewProvider)(void);
/// Asks for the preview over the current drop target to be made again.
- (void)setNeedsDropPreviewUpdate API_AVAILABLE(ios(17.4));
@end

NS_ASSUME_NONNULL_END
