#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// How lines of text sit between the left and right edges of their box.
/// The numbering is the one of the target: center is 1 and right is 2 where the iOS values are used (arm64), the other way round on x86_64 macOS.
typedef NS_ENUM(NSInteger, NSTextAlignment) {
    /// Lines start at the left edge.
    NSTextAlignmentLeft = 0,
#if TARGET_ABI_USES_IOS_VALUES
    /// Lines are centered.
    NSTextAlignmentCenter = 1,
    /// Lines end at the right edge.
    NSTextAlignmentRight = 2,
#else
    NSTextAlignmentRight = 1,
    NSTextAlignmentCenter = 2,
#endif
    /// Lines fill the width, stretching the spaces.
    NSTextAlignmentJustified = 3,
    /// Left or right, whichever the script of the text calls for.
    NSTextAlignmentNatural = 4,
};

/// The direction text is written in.
typedef NS_ENUM(NSInteger, NSWritingDirection) {
    /// Whatever the text's language calls for.
    NSWritingDirectionNatural = -1,
    /// Left to right.
    NSWritingDirectionLeftToRight = 0,
    /// Right to left.
    NSWritingDirectionRightToLeft = 1,
};

#else
typedef NS_ENUM(NSInteger, NSTextAlignment);
typedef NS_ENUM(NSInteger, NSWritingDirection);
#endif

NS_ASSUME_NONNULL_END
