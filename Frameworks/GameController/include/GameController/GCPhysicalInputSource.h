#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCInputNames.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GCPhysicalInputSourceDirection : NSUInteger;
typedef enum GCPhysicalInputSourceDirection GCPhysicalInputSourceDirection;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) GCPhysicalInputSourceDirection : NSUInteger {
    GCPhysicalInputSourceDirectionNotApplicable = 0,
    GCPhysicalInputSourceDirectionUp = (1 << 0UL),
    GCPhysicalInputSourceDirectionRight = (1 << 1UL),
    GCPhysicalInputSourceDirectionDown = (1 << 2UL),
    GCPhysicalInputSourceDirectionLeft = (1 << 3UL)
};

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0))
@protocol GCPhysicalInputSource <NSObject>
@property (readonly, copy) NSSet<NSString<GCPhysicalInputElementName> *> * _Nonnull elementAliases;
@property (readonly, copy, nullable) NSString *elementLocalizedName;
@property (readonly, copy, nullable) NSString *sfSymbolsName;
@property (readonly) GCPhysicalInputSourceDirection direction;
@end

#ifdef __cplusplus
}
#endif
