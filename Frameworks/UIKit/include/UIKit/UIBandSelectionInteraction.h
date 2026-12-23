#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UICommand.h>

NS_ASSUME_NONNULL_BEGIN

/// Where a band selection is.
typedef NS_ENUM(NSInteger, UIBandSelectionInteractionState) {
    /// No band is being drawn.
    UIBandSelectionInteractionStatePossible = 0,
    /// A band has just begun.
    UIBandSelectionInteractionStateBegan,
    /// The band is being dragged out.
    UIBandSelectionInteractionStateSelecting,
    /// The band has been let go.
    UIBandSelectionInteractionStateEnded,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

/// Lets the user drag out a rectangle with the pointer to select what it
/// covers. A platform layer drives the drag through the _compat methods.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIBandSelectionInteraction : NSObject <UIInteraction>
/// Whether bands can be drawn; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// Where the band is.
@property (nonatomic, readonly) UIBandSelectionInteractionState state;
/// The band, in the view's coordinates; the null rectangle when there is none.
@property (nonatomic, readonly) CGRect selectionRect NS_REFINED_FOR_SWIFT;
/// The modifier keys held when the band began.
@property (nonatomic, readonly) UIKeyModifierFlags initialModifierFlags;
/// Whether a band may begin at the point; begins anywhere when nil.
@property (nonatomic, copy, nullable) BOOL (^shouldBeginHandler)(UIBandSelectionInteraction *interaction, CGPoint point);
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// An interaction that calls the handler each time the band changes.
- (instancetype)initWithSelectionHandler:(void (^)(UIBandSelectionInteraction *interaction))selectionHandler;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// Begins a band at the point, in the view's coordinates, if the handler
/// allows it; returns whether it began.
- (BOOL)_compatBeginAtPoint:(CGPoint)point modifierFlags:(UIKeyModifierFlags)modifierFlags;
/// Drags the band's far corner to the point.
- (void)_compatMoveToPoint:(CGPoint)point;
/// Lets the band go.
- (void)_compatEnd;
@end

NS_ASSUME_NONNULL_END
