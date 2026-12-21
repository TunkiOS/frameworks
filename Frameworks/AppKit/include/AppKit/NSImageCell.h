#import <Foundation/Foundation.h>
#import <AppKit/NSCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// How a picture is fitted to the rectangle it is drawn in.
typedef NS_ENUM(NSUInteger, NSImageScaling) {
    /// Shrunk to fit if it is too big, with its proportions kept.
    NSImageScaleProportionallyDown = 0,
    /// Stretched on each axis to fill the rectangle.
    NSImageScaleAxesIndependently = 1,
    /// Drawn at its own size, cropped if it is too big.
    NSImageScaleNone = 2,
    /// Scaled up or down to fit, with its proportions kept.
    NSImageScaleProportionallyUpOrDown = 3,
} NS_SWIFT_NAME(NSImageScaling);

/// A cell that shows a picture, scaled and placed inside an optional frame.
/// Its value is its image.
NS_SWIFT_UI_ACTOR
@interface NSImageCell : NSCell

/// Makes an image cell with no image.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an image cell; the text is ignored.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes an image cell showing the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// Where the picture sits when it is smaller than the frame.
@property NSImageAlignment imageAlignment;
/// How the picture is fitted to the frame.
@property NSImageScaling imageScaling;
/// The frame drawn around the picture.
@property NSImageFrameStyle imageFrameStyle;

@end

NS_ASSUME_NONNULL_END
