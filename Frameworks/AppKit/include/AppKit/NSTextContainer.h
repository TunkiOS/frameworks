#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSText.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A region that text flows into: a rectangle of a given size, less any
/// excluded paths, with padding at the line ends. A layout manager fills its
/// containers one after another. A container shows in a text view.
@interface NSTextContainer : NSObject <NSSecureCoding>

/// Makes a container of the size.
- (instancetype)initWithSize:(CGSize)size NS_DESIGNATED_INITIALIZER;
/// Makes a container of the size that has no limit: ten million points each way.
- (instancetype)init;
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The width and height of the region. Changing it tells the layout manager.
@property CGSize size;
/// The older name of the size.
@property NSSize containerSize;
/// Makes a container of the size.
- (instancetype)initWithContainerSize:(NSSize)aContainerSize;
/// What happens to a line that does not fit.
@property NSLineBreakMode lineBreakMode;
/// Paths text must stay out of, in the container's coordinates.
@property (copy) NSArray<NSBezierPath *> *exclusionPaths;
/// The space kept free at both ends of every line: five points to begin with.
@property CGFloat lineFragmentPadding;
/// The most lines the container takes; zero for no limit.
@property NSUInteger maximumNumberOfLines;
/// The part of a proposed line rectangle that text may use: the rectangle cut to the container and its left-most free piece (right-most for right-to-left text), with the rest of the line, if any is free, in `remainingRect`. An empty rectangle if the line does not fit.
- (CGRect)lineFragmentRectForProposedRect:(CGRect)proposedRect atIndex:(NSUInteger)characterIndex writingDirection:(NSWritingDirection)baseWritingDirection remainingRect:(nullable CGRect *)remainingRect;
/// Whether the container is a plain rectangle: it has no exclusion paths.
@property (readonly, getter=isSimpleRectangularTextContainer) BOOL simpleRectangularTextContainer;
/// Whether the width follows the width of the text view.
@property BOOL widthTracksTextView;
/// Whether the height follows the height of the text view.
@property BOOL heightTracksTextView;
/// The text view that shows the container, not retained.
@property (weak, nullable) NSTextView *textView;
/// Gives the container another layout manager, which takes its place in the text storage's list, and hands this one's text to it.
- (void)replaceLayoutManager:(NSLayoutManager *)newLayoutManager NS_SWIFT_NAME(replaceLayoutManager(_:));

@end

/// The ways of finding line rectangles and points from before lines took a writing direction.
@interface NSTextContainer (NSTextContainerDeprecated)
/// The part of the proposed rectangle text may use, swept to the left for right-to-left lines and to the right otherwise; the movement direction is not used.
- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect sweepDirection:(NSLineSweepDirection)sweepDirection movementDirection:(NSLineMovementDirection)movementDirection remainingRect:(nullable NSRectPointer)remainingRect API_DEPRECATED_WITH_REPLACEMENT("-lineFragmentRectForProposedRect:atIndex:writingDirection:remainingRect:", macos(10.0, API_TO_BE_DEPRECATED));
/// Whether the point is inside the container's rectangle, its far edges left out.
/// QUIRK: exclusion paths are not consulted, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
- (BOOL)containsPoint:(NSPoint)point API_DEPRECATED("", macos(10.0,10.11));
@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSTextContainer (UnretainedReferences)

/// The layout manager that fills the container, not retained.
@property (nullable, assign) NSLayoutManager *layoutManager;
/// The TextKit 2 layout manager the container belongs to, not retained.
@property (nullable, readonly, weak) NSTextLayoutManager *textLayoutManager;

@end

#endif

NS_ASSUME_NONNULL_END
