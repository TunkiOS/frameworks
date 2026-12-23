#import <Foundation/Foundation.h>

@protocol UITraitDefinition, UICGFloatTraitDefinition, UINSIntegerTraitDefinition, UIObjectTraitDefinition;

NS_ASSUME_NONNULL_BEGIN

/// A trait class.
typedef Class<UITraitDefinition> UITrait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A trait class whose values are floating-point numbers.
typedef Class<UICGFloatTraitDefinition> UICGFloatTrait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A trait class whose values are integers.
typedef Class<UINSIntegerTraitDefinition> UINSIntegerTrait API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A trait class whose values are objects.
typedef Class<UIObjectTraitDefinition> UIObjectTrait API_AVAILABLE(ios(17.0), macCatalyst(17.0));

NS_ASSUME_NONNULL_END
