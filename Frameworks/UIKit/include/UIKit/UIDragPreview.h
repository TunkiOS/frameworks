#import <Foundation/Foundation.h>
#import <UIKit/UITargetedPreview.h>

NS_ASSUME_NONNULL_BEGIN

/// The parameters of a drag preview.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDragPreviewParameters : UIPreviewParameters
@end

/// The image of an item while it is being dragged: a view and how to draw it.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDragPreview : NSObject <NSCopying>

/// A preview drawing the view with the parameters.
- (instancetype)initWithView:(UIView *)view parameters:(UIDragPreviewParameters *)parameters NS_DESIGNATED_INITIALIZER;
/// A preview drawing the view with default parameters.
- (instancetype)initWithView:(UIView *)view;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The view drawn.
@property (nonatomic, readonly) UIView *view;
/// How the view is drawn.
@property (nonatomic, readonly, copy) UIDragPreviewParameters *parameters;

@end

/// Where a drag preview is placed.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDragPreviewTarget : UIPreviewTarget
@end

/// A drag preview with the place it is drawn.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITargetedDragPreview : UITargetedPreview
@end

/// The drag preview's own form of retargeting, answered by
/// `UITargetedPreview`'s, which keeps the class of the preview.
@interface UITargetedDragPreview (Retargeting)
/// The same preview, drawn at another target.
- (UITargetedDragPreview *)retargetedPreviewWithTarget:(UIDragPreviewTarget *)newTarget;
@end

/// Previews that show a link.
@interface UIDragPreview (URLPreviews)
/// A preview showing the link's address.
+ (instancetype)previewForURL:(NSURL *)url NS_SWIFT_NAME(preview(for:)) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// A preview showing the title over the link's address; without a title,
/// the same as `previewForURL:`.
+ (instancetype)previewForURL:(NSURL *)url title:(NSString * _Nullable)title NS_SWIFT_NAME(preview(for:title:)) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// Targeted previews that show a link.
@interface UITargetedDragPreview (URLPreviews)
/// A preview showing the link's address, at the target.
+ (instancetype)previewForURL:(NSURL *)url target:(UIDragPreviewTarget *)target NS_SWIFT_NAME(preview(for:target:)) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// A preview showing the title over the link's address, at the target;
/// without a title, the same as `previewForURL:target:`.
+ (instancetype)previewForURL:(NSURL *)url title:(NSString * _Nullable)title target:(UIDragPreviewTarget *)target NS_SWIFT_NAME(preview(for:title:target:)) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

NS_ASSUME_NONNULL_END
