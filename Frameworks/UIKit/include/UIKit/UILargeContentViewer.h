#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIView.h>
#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UILargeContentViewerInteractionDelegate;
@class UIImage, UIViewController;

/// An item that can show a large copy of itself in the centre of the screen
/// for people who use large text sizes.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UILargeContentViewerItem <NSObject>
/// Whether the item shows the large copy.
@property (nonatomic, assign, readonly) BOOL showsLargeContentViewer;
/// The title in the large copy.
@property (nullable, nonatomic, copy, readonly) NSString *largeContentTitle;
/// The image in the large copy.
@property (nullable, nonatomic, strong, readonly) UIImage *largeContentImage;
/// Whether the image is scaled up.
@property (nonatomic, assign, readonly) BOOL scalesLargeContentImage;
/// The insets around the image.
@property (nonatomic, assign, readonly) UIEdgeInsets largeContentImageInsets;
@end

/// The large content values of a view.
@interface UIView (UILargeContentViewer) <UILargeContentViewerItem>
/// Whether the view shows a large copy; NO at first.
@property (nonatomic, assign, readwrite) BOOL showsLargeContentViewer API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// The title; nil at first.
@property (nullable, nonatomic, copy, readwrite) NSString *largeContentTitle API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// The image; nil at first.
@property (nullable, nonatomic, strong, readwrite) UIImage *largeContentImage API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether the image is scaled up; NO at first.
@property (nonatomic, assign, readwrite) BOOL scalesLargeContentImage API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
/// The insets around the image; zero at first.
@property (nonatomic, assign, readwrite) UIEdgeInsets largeContentImageInsets API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos);
@end

/// Shows the large copy of the item under a long press. There is no large
/// content viewer here: the system setting it follows is off, so the copy
/// is never shown and the press only finds the item.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UILargeContentViewerInteraction : NSObject <UIInteraction>
/// An interaction with the delegate, which is not retained.
- (instancetype)initWithDelegate:(nullable id<UILargeContentViewerInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// The object that finds items; not retained.
@property (nonatomic, nullable, weak, readonly) id<UILargeContentViewerInteractionDelegate> delegate;
/// The long press that shows the copy, for other recognizers to wait on.
@property (nonatomic, strong, readonly) UIGestureRecognizer *gestureRecognizerForExclusionRelationship;
/// Whether large content viewing is on; NO, as there is no such setting here.
@property (class, nonatomic, readonly, getter=isEnabled) BOOL enabled;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;

/// The item at the point, in the view's coordinates: the delegate's, else
/// the deepest subview there that shows a large copy.
- (nullable id<UILargeContentViewerItem>)_compatItemAtPoint:(CGPoint)point;
@end

/// Finds items for a large content viewer interaction and hears when it ends.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UILargeContentViewerInteractionDelegate <NSObject>
@optional
/// The press ended on the item, at the point.
- (void)largeContentViewerInteraction:(UILargeContentViewerInteraction *)interaction didEndOnItem:(nullable id<UILargeContentViewerItem>)item atPoint:(CGPoint)point;
/// The item at the point.
- (nullable id<UILargeContentViewerItem>)largeContentViewerInteraction:(UILargeContentViewerInteraction *)interaction itemAtPoint:(CGPoint)point;
/// The controller the large copy is shown over.
- (UIViewController *)viewControllerForLargeContentViewerInteraction:(UILargeContentViewerInteraction *)interaction;
@end

NS_ASSUME_NONNULL_END
