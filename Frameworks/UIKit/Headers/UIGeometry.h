#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The sides of a rectangle, as a set; used to name screen edges.
typedef NS_OPTIONS(NSUInteger, UIRectEdge) {
    UIRectEdgeNone = 0,
    UIRectEdgeTop = 1 << 0,
    UIRectEdgeLeft = 1 << 1,
    UIRectEdgeBottom = 1 << 2,
    UIRectEdgeRight = 1 << 3,
    UIRectEdgeAll = UIRectEdgeTop | UIRectEdgeLeft | UIRectEdgeBottom | UIRectEdgeRight,
} NS_SWIFT_NAME(UIRectEdge);

NS_ASSUME_NONNULL_END
