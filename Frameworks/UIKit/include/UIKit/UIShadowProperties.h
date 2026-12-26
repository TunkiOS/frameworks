#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIBezierPath;

/// The shadow under a background configuration. One with no opacity, as a new one has, is not drawn.
NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface UIShadowProperties : NSObject <NSCopying, NSSecureCoding>

/// The shadow's color; black to start with.
@property (nonatomic, strong) UIColor *color;
/// The shadow's opacity, from 0 to 1.
@property (nonatomic, assign) CGFloat opacity;
/// How far the shadow is blurred.
@property (nonatomic, assign) CGFloat radius;
/// How far the shadow is moved from the background.
@property (nonatomic, assign) CGSize offset;
/// The outline the shadow follows, or nil for that of what the background shows.
@property (nonatomic, copy, nullable) UIBezierPath *path;

@end

NS_ASSUME_NONNULL_END
