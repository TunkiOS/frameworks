#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

/// The drop shadow text is drawn with, the value of an attributed string's shadow attribute.
API_AVAILABLE(macos(10.0), ios(6.0), watchos(2.0), tvos(9.0), visionos(1.0))
@interface NSShadow : NSObject <NSCopying, NSSecureCoding>
/// A shadow right under the text, with no blur, in black at a third of full opacity.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a shadow from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// How far the shadow is moved from the text, right and down.
@property (nonatomic) CGSize shadowOffset;
/// How far the shadow's edge is blurred.
@property (nonatomic) CGFloat shadowBlurRadius;
/// The shadow's color; nil restores black at a third of full opacity.
@property (nullable, copy, nonatomic) id shadowColor;
@end

NS_ASSUME_NONNULL_END
