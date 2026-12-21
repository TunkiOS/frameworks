#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSControl.h>

NS_ASSUME_NONNULL_BEGIN

/// The bar beside a scroll view's content that shows how much of the
/// document is in view and how far it is scrolled: a knob in a slot, as long
/// in proportion as the part shown. Dragging the knob or clicking the slot
/// scrolls the scroll view it belongs to.
NS_SWIFT_UI_ACTOR
@interface NSScroller : NSControl

/// Makes a scroller with the frame; it is vertical when taller than wide.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;

/// Whether the class draws correctly as an overlay scroller; yes here.
@property (class, readonly, getter=isCompatibleWithOverlayScrollers) BOOL compatibleWithOverlayScrollers;
/// The thickness of a scroller of a size and style.
+ (CGFloat)scrollerWidthForControlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle;
/// The style the system prefers for scrollers; overlay here.
@property (class, readonly) NSScrollerStyle preferredScrollerStyle;
/// Whether the scroller lies over the content or beside it.
@property NSScrollerStyle scrollerStyle;
/// The colouring of the knob.
@property NSScrollerKnobStyle knobStyle;
/// A part's rectangle in the scroller's coordinates.
- (NSRect)rectForPart:(NSScrollerPart)partCode;
/// Works out which parts fit; the usable parts follow from the scroller's state here.
- (void)checkSpaceForParts;
/// The parts the scroller can show: all of them when it is enabled, none otherwise.
@property (readonly) NSUsableScrollerParts usableParts;
/// Draws the knob; nothing here, as the knob is drawn with the scroller.
- (void)drawKnob;
/// Draws the slot; nothing here.
- (void)drawKnobSlotInRect:(NSRect)slotRect highlight:(BOOL)flag;
/// The part under a point in the window's coordinates, or none when the scroller is disabled.
- (NSScrollerPart)testPart:(NSPoint)point;
/// Follows the mouse while it drags the knob.
- (void)trackKnob:(NSEvent *)event NS_SWIFT_NAME(trackKnob(with:));
/// The part the last mouse down landed on.
@property (readonly) NSScrollerPart hitPart;
/// How much of the document is in view, from 0 to 1; values outside are clamped.
@property CGFloat knobProportion;
/// The size the scroller is drawn at, which sets its width.
@property NSControlSize controlSize;

@end

/// Older members of scrollers.
@interface NSScroller (NSDeprecated)
/// The thickness of a regular legacy scroller.
+ (CGFloat)scrollerWidth;
/// The thickness of a legacy scroller of a size.
+ (CGFloat)scrollerWidthForControlSize:(NSControlSize)controlSize;
/// Sets the value and the knob proportion together.
- (void)setFloatValue:(float)value knobProportion:(CGFloat)proportion;
/// Where the arrows go; scrollers have none now, so it is only kept.
@property NSScrollArrowPosition arrowsPosition;
/// The tint of the scroller; only kept.
@property NSControlTint controlTint;
/// Highlights the scroller; nothing here.
- (void)highlight:(BOOL)flag;
/// Follows the mouse on an arrow; there are none.
- (void)trackScrollButtons:(NSEvent *)event NS_SWIFT_NAME(trackScrollButtons(with:));
/// Draws the parts; nothing here.
- (void)drawParts;
/// Draws an arrow; there are none.
- (void)drawArrow:(NSScrollerArrow)whichArrow highlight:(BOOL)flag NS_SWIFT_NAME(drawArrow(_:highlight:));
@end

NS_ASSUME_NONNULL_END
