#import <Foundation/Foundation.h>

@protocol UITraitDefinition, UICGFloatTraitDefinition, UINSIntegerTraitDefinition, UIObjectTraitDefinition;

NS_ASSUME_NONNULL_BEGIN

/// A trait class.
typedef Class<UITraitDefinition> UITrait;
/// A trait class whose values are floating-point numbers.
typedef Class<UICGFloatTraitDefinition> UICGFloatTrait;
/// A trait class whose values are integers.
typedef Class<UINSIntegerTraitDefinition> UINSIntegerTrait;
/// A trait class whose values are objects.
typedef Class<UIObjectTraitDefinition> UIObjectTrait;

NS_ASSUME_NONNULL_END
