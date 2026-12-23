#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIGeometry.h>

NS_ASSUME_NONNULL_BEGIN

@class UIScrollView;

/// Marks a view as holding controls that sit over an edge of a scroll view,
/// so that the scroll view's edge effect can take them into account. No edge
/// effect is drawn here; the values are kept for the scroll view to read.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIScrollEdgeElementContainerInteraction : NSObject <UIInteraction>
/// The scroll view whose edge the view sits over; not retained.
@property (nonatomic, nullable, weak) UIScrollView *scrollView;
/// The edge; none at first.
@property (nonatomic) UIRectEdge edge;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
@end

NS_ASSUME_NONNULL_END
