#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// A view that extends its content view's look beyond the content, under
/// bars and sidebars.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface UIBackgroundExtensionView : UIView
/// An empty view at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// A view read from an archive, with no content view.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The view shown, a subview of this one; nil at first.
@property (nonatomic, strong, nullable) UIView *contentView;
/// Whether layout gives the content view this view's bounds; YES at first.
@property (nonatomic, assign) BOOL automaticallyPlacesContentView;
@end

NS_ASSUME_NONNULL_END
