#import <Foundation/Foundation.h>
// The insets, offsets and their helpers, which programs reach through this header.
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// The sides of a rectangle, as a set; used to name screen edges.
typedef NS_OPTIONS(NSUInteger, UIRectEdge) {
    /// No side.
    UIRectEdgeNone = 0,
    /// The top side.
    UIRectEdgeTop = 1 << 0,
    /// The left side.
    UIRectEdgeLeft = 1 << 1,
    /// The bottom side.
    UIRectEdgeBottom = 1 << 2,
    /// The right side.
    UIRectEdgeRight = 1 << 3,
    /// All four sides.
    UIRectEdgeAll = UIRectEdgeTop | UIRectEdgeLeft | UIRectEdgeBottom | UIRectEdgeRight,
} NS_SWIFT_NAME(UIRectEdge);

/// The edges of a rectangle, named by reading direction.
typedef NS_OPTIONS(NSUInteger, NSDirectionalRectEdge) {
    /// No edge.
    NSDirectionalRectEdgeNone = 0,
    /// The top edge.
    NSDirectionalRectEdgeTop = 1 << 0,
    /// The edge where lines start: the left in left-to-right text.
    NSDirectionalRectEdgeLeading = 1 << 1,
    /// The bottom edge.
    NSDirectionalRectEdgeBottom = 1 << 2,
    /// The edge where lines end: the right in left-to-right text.
    NSDirectionalRectEdgeTrailing = 1 << 3,
    /// All four edges.
    NSDirectionalRectEdgeAll = NSDirectionalRectEdgeTop | NSDirectionalRectEdgeLeading | NSDirectionalRectEdgeBottom | NSDirectionalRectEdgeTrailing
} API_AVAILABLE(ios(13.0), watchos(6.0));

/// The two axes of the plane, as a set.
typedef NS_OPTIONS(NSUInteger, UIAxis) {
    /// Neither axis.
    UIAxisNeither = 0,
    /// The horizontal axis.
    UIAxisHorizontal = 1 << 0,
    /// The vertical axis.
    UIAxisVertical = 1 << 1,
    /// Both axes.
    UIAxisBoth = UIAxisHorizontal | UIAxisVertical,
} API_AVAILABLE(ios(13.4));

NS_ASSUME_NONNULL_END
