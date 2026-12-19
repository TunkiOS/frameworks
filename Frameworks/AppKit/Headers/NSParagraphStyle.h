#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What happens to a line of text that is longer than the room it has.
typedef NS_ENUM(NSInteger, NSLineBreakMode) {
    /// The line wraps at a word boundary.
    NSLineBreakByWordWrapping = 0,
    /// The line wraps at any character.
    NSLineBreakByCharWrapping = 1,
    /// The line is cut off at the edge.
    NSLineBreakByClipping = 2,
    /// The start of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingHead = 3,
    /// The end of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingTail = 4,
    /// The middle of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingMiddle = 5,
};

NS_ASSUME_NONNULL_END
