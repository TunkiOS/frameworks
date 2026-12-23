#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCInputNames.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GCPhysicalInputSourceDirection : NSUInteger;
typedef enum GCPhysicalInputSourceDirection GCPhysicalInputSourceDirection;

/// Which direction of a part a value comes from.
enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) GCPhysicalInputSourceDirection : NSUInteger {
    /// It has none.
    GCPhysicalInputSourceDirectionNotApplicable = 0,
    /// Up.
    GCPhysicalInputSourceDirectionUp = (1 << 0UL),
    /// Right.
    GCPhysicalInputSourceDirectionRight = (1 << 1UL),
    /// Down.
    GCPhysicalInputSourceDirectionDown = (1 << 2UL),
    /// Left.
    GCPhysicalInputSourceDirectionLeft = (1 << 3UL)
};

/// What on a device a value comes from.
API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0))
@protocol GCPhysicalInputSource <NSObject>
/// The names of the part.
@property (readonly, copy) NSSet<NSString<GCPhysicalInputElementName> *> * _Nonnull elementAliases;
/// The part's name for people.
@property (readonly, copy, nullable) NSString *elementLocalizedName;
/// The symbol for it.
@property (readonly, copy, nullable) NSString *sfSymbolsName;
/// Which direction of the part.
@property (readonly) GCPhysicalInputSourceDirection direction;
@end

#ifdef __cplusplus
}
#endif
