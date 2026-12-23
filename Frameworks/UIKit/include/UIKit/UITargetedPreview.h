#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIColor.h>
#import <UIKit/UIBezierPath.h>

NS_ASSUME_NONNULL_BEGIN

/// How a preview of a view is drawn: the part of the view it shows, the
/// shape of its shadow and the color behind it.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPreviewParameters : NSObject <NSCopying>

/// Parameters that show the whole view on the system background color.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Parameters for a run of text: the visible path is a rounded shape around
/// each line's rectangle, given in the view's coordinates.
- (instancetype)initWithTextLineRects:(NSArray<NSValue *> *)textLineRects;

/// The part of the view shown, in its coordinates; nil for all of it.
@property (nonatomic, copy, nullable) UIBezierPath *visiblePath;
/// The outline the shadow follows; nil to follow the visible path.
@property (nonatomic, copy, nullable) UIBezierPath *shadowPath API_AVAILABLE(ios(14.0));
/// The color behind the view; setting nil brings back the default.
@property (nonatomic, copy, null_resettable) UIColor *backgroundColor;

@end

/// Where a preview is placed: a point in a container view, and a transform.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPreviewTarget : NSObject <NSCopying>

/// A target at the point in the container, which must be in a window, with
/// the transform applied.
- (instancetype)initWithContainer:(UIView *)container center:(CGPoint)center transform:(CGAffineTransform)transform NS_DESIGNATED_INITIALIZER;
/// A target at the point in the container, with no transform.
- (instancetype)initWithContainer:(UIView *)container center:(CGPoint)center;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The view the preview is placed in.
@property (nonatomic, readonly) UIView *container;
/// Where the preview's center goes, in the container's coordinates.
@property (nonatomic, readonly) CGPoint center;
/// The transform applied to the preview there.
@property (nonatomic, readonly) CGAffineTransform transform;

@end

/// A view to draw as a preview, how to draw it and where.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITargetedPreview : NSObject <NSCopying>

/// A preview of the view, drawn with the parameters at the target.
- (instancetype)initWithView:(UIView *)view parameters:(__kindof UIPreviewParameters *)parameters target:(__kindof UIPreviewTarget *)target NS_DESIGNATED_INITIALIZER;
/// A preview of the view, which must be in a window, drawn with the
/// parameters where the view is now.
- (instancetype)initWithView:(UIView *)view parameters:(__kindof UIPreviewParameters *)parameters;
/// A preview of the view, which must be in a window, drawn where it is now.
- (instancetype)initWithView:(UIView *)view;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// Where the preview is drawn.
@property (nonatomic, readonly) __kindof UIPreviewTarget *target;
/// The view drawn.
@property (nonatomic, readonly) UIView *view;
/// How the view is drawn.
@property (nonatomic, readonly, copy) __kindof UIPreviewParameters *parameters;
/// The size of the view's bounds.
@property (nonatomic, readonly) CGSize size;

/// The same preview, drawn at another target.
- (__kindof UITargetedPreview *)retargetedPreviewWithTarget:(__kindof UIPreviewTarget *)newTarget;

@end

NS_ASSUME_NONNULL_END
