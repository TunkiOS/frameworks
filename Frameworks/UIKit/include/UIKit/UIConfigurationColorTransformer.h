#import <Foundation/Foundation.h>

@class UIColor;

NS_ASSUME_NONNULL_BEGIN

/// A block that turns one color into another, such as a tint into a faded tint.
typedef UIColor *_Nonnull (^UIConfigurationColorTransformer)(UIColor *color) NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

/// Makes a color gray of the same lightness, keeping its alpha.
FOUNDATION_EXTERN const UIConfigurationColorTransformer UIConfigurationColorTransformerGrayscale API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Gives the color to tint with: the color it is given.
FOUNDATION_EXTERN const UIConfigurationColorTransformer UIConfigurationColorTransformerPreferredTint API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Gives the translucent black that monochrome images are tinted with, whatever color it is given.
FOUNDATION_EXTERN const UIConfigurationColorTransformer UIConfigurationColorTransformerMonochromeTint API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
