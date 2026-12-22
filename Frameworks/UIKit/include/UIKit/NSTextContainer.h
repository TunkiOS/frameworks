#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextContainer;
@class NSLayoutManager, NSTextLayoutManager, UIBezierPath;
@protocol NSTextLayoutOrientationProvider;

/// A region that text flows into: a rectangle of a given size, less any
/// excluded paths, with padding at the line ends. A layout manager fills its
/// containers one after another. A container shows in a text view.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextContainer : NSObject <NSSecureCoding, NSTextLayoutOrientationProvider>
/// Makes a container of the size.
- (instancetype)initWithSize:(CGSize)size NS_DESIGNATED_INITIALIZER API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Reads a container from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The width and height of the region. Changing it tells the layout manager.
@property (NS_NONATOMIC_IOSONLY) CGSize size API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What happens to a line that does not fit.
@property (NS_NONATOMIC_IOSONLY) NSLineBreakMode lineBreakMode API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Paths text must stay out of, in the container's coordinates.
@property (copy, NS_NONATOMIC_IOSONLY) NSArray<UIBezierPath *> *exclusionPaths API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The space kept free at both ends of every line: five points to begin with.
@property (NS_NONATOMIC_IOSONLY) CGFloat lineFragmentPadding;
/// The most lines the container takes; zero for no limit.
@property (NS_NONATOMIC_IOSONLY) NSUInteger maximumNumberOfLines API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The part of a proposed line rectangle that text may use: the rectangle cut to the container and its left-most free piece (right-most for right-to-left text), with the rest of the line, if any is free, in `remainingRect`. An empty rectangle if the line does not fit.
- (CGRect)lineFragmentRectForProposedRect:(CGRect)proposedRect atIndex:(NSUInteger)characterIndex writingDirection:(NSWritingDirection)baseWritingDirection remainingRect:(nullable CGRect *)remainingRect API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether the container is a plain rectangle: it has no exclusion paths.
@property (getter=isSimpleRectangularTextContainer, readonly, NS_NONATOMIC_IOSONLY) BOOL simpleRectangularTextContainer API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether the width follows the width of the text view.
@property (NS_NONATOMIC_IOSONLY) BOOL widthTracksTextView;
/// Whether the height follows the height of the text view.
@property (NS_NONATOMIC_IOSONLY) BOOL heightTracksTextView;
@end

/// Members the layout manager uses to manage the containers it fills.
@interface NSTextContainer (NSTextContainer_NSLayoutManagerInterface)
/// Gives the container another layout manager, which takes its place in the text storage's list, and hands this one's text to it.
- (void)replaceLayoutManager:(NSLayoutManager *)newLayoutManager NS_SWIFT_NAME(replaceLayoutManager(_:)) API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface NSTextContainer (UnretainedReferences)
/// The TextKit 2 layout manager the container belongs to, not retained.
@property (weak, nullable, readonly, NS_NONATOMIC_IOSONLY) NSTextLayoutManager *textLayoutManager API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The layout manager that fills the container, not retained.
@property (nullable, assign, NS_NONATOMIC_IOSONLY) NSLayoutManager *layoutManager API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
