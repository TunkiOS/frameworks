#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

/// The kind of look a visual effect view gives what is behind and inside it.
/// A plain visual effect does nothing; its subclasses name the looks.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIVisualEffect : NSObject <NSCopying, NSSecureCoding>
/// A plain effect.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// An effect read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@end

/// An effect that tints the effect view with one color.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIColorEffect : UIVisualEffect
/// Sets the color, for the factory; nil is a clear color.
- (void)_compatSetColor:(nullable UIColor *)color;
@end

@interface UIColorEffect (UIColorEffectFactories)
/// An effect of the color; nil gives a clear color.
+ (instancetype)effectWithColor:(nullable UIColor *)color API_AVAILABLE(ios(26.1)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
