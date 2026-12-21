#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSScrollView;

NS_ASSUME_NONNULL_BEGIN

/// A strip a scroll view shows beside (vertical) or above (horizontal) its
/// clip view, measuring its document. It draws its background, then its hash
/// marks and labels, then its markers, each by a method a subclass may
/// override. Its thickness is the rule's, the markers' and the accessory view's.
NS_SWIFT_UI_ACTOR
@interface NSRulerView : NSView

/// Makes a ruler with the frame, vertical.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a ruler from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a ruler for a scroll view, along the orientation.
- (instancetype)initWithScrollView:(nullable NSScrollView *)scrollView orientation:(NSRulerOrientation)orientation;
/// Adds a unit that rulers can measure in, with the steps its marks are divided into.
+ (void)registerUnitWithName:(NSRulerViewUnitName)unitName abbreviation:(NSString *)abbreviation unitToPointsConversionFactor:(CGFloat)conversionFactor stepUpCycle:(NSArray<NSNumber *> *)stepUpCycle stepDownCycle:(NSArray<NSNumber *> *)stepDownCycle;
/// The scroll view the ruler belongs to; not retained.
@property (weak, nullable) NSScrollView *scrollView;
/// Whether the ruler runs across (horizontal) or down (vertical).
@property NSRulerOrientation orientation;
/// Where the rule's baseline is, measured from the edge away from the content.
@property (readonly) CGFloat baselineLocation;
/// How thick the ruler must be: its rule, its markers' room and its accessory view's.
@property (readonly) CGFloat requiredThickness;
/// The thickness of the rule itself.
@property CGFloat ruleThickness;
/// The room kept for markers.
@property CGFloat reservedThicknessForMarkers;
/// The room kept for the accessory view.
@property CGFloat reservedThicknessForAccessoryView;
/// The unit the marks count in.
@property (copy) NSRulerViewUnitName measurementUnits;
/// Where zero is, from the client view's origin.
@property CGFloat originOffset;
/// The view the ruler measures; not retained.
@property (weak, nullable) NSView *clientView;
/// Adds a marker.
- (void)addMarker:(NSRulerMarker *)marker;
/// Removes a marker.
- (void)removeMarker:(NSRulerMarker *)marker;
/// The markers, or nil when there are none.
@property (copy, nullable) NSArray<NSRulerMarker *> *markers;
/// Follows the mouse while it moves a marker; no here.
- (BOOL)trackMarker:(NSRulerMarker *)marker withMouseEvent:(NSEvent *)event;
/// A view shown in the ruler's accessory area.
@property (strong, nullable) NSView *accessoryView;
/// Moves a temporary line along the ruler; it is drawn again.
- (void)moveRulerlineFromLocation:(CGFloat)oldLocation toLocation:(CGFloat)newLocation;
/// Has the marks drawn again.
- (void)invalidateHashMarks;
/// Draws the marks and their labels; nothing here.
- (void)drawHashMarksAndLabelsInRect:(NSRect)rect;
/// Draws the markers; nothing here.
- (void)drawMarkersInRect:(NSRect)rect;
/// A horizontal ruler is flipped; a vertical one as its scroll view's document is.
@property (readonly, getter=isFlipped) BOOL flipped;

@end

NS_ASSUME_NONNULL_END
