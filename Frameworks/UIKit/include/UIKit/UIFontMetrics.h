#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFont.h>
#import <UIKit/UIFontDescriptor.h>

NS_ASSUME_NONNULL_BEGIN

/// Scales fonts and lengths along a text style's curve, as the person's chosen text size grows or shrinks.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(11.0),tvos(11.0),watchos(4.0))
@interface UIFontMetrics : NSObject

/// The metrics of the body style.
@property (class, readonly, strong) UIFontMetrics *defaultMetrics;
/// Metrics that scale along a text style's curve.
- (instancetype)initForTextStyle:(UIFontTextStyle)textStyle NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The font at the size its own size scales to for the person's text size.
- (UIFont *)scaledFontForFont:(UIFont *)font;
/// The scaled font, no larger than a size.
- (UIFont *)scaledFontForFont:(UIFont *)font maximumPointSize:(CGFloat)maximumPointSize;
/// The font scaled for a trait collection's text size.
- (UIFont *)scaledFontForFont:(UIFont *)font compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection API_UNAVAILABLE(watchos);
/// The font scaled for a trait collection's text size, no larger than a size.
- (UIFont *)scaledFontForFont:(UIFont *)font maximumPointSize:(CGFloat)maximumPointSize compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection API_UNAVAILABLE(watchos);
/// A length scaled for the person's text size.
- (CGFloat)scaledValueForValue:(CGFloat)value NS_SWIFT_NAME(scaledValue(for:));
/// A length scaled for a trait collection's text size.
- (CGFloat)scaledValueForValue:(CGFloat)value compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(scaledValue(for:compatibleWith:)) API_UNAVAILABLE(watchos);

@end

/// Metrics made for the class they are sent to.
API_AVAILABLE(ios(11.0),tvos(11.0),watchos(4.0))
@interface UIFontMetrics (UIFontMetricsFactories)
/// The metrics of a text style.
+ (instancetype)metricsForTextStyle:(UIFontTextStyle)textStyle;
@end

NS_ASSUME_NONNULL_END
