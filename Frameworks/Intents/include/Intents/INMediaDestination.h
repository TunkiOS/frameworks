#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMediaDestinationType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaDestination : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)libraryDestination;
+ (nonnull instancetype)playlistDestinationWithName:(nonnull NSString *)playlistName;
@property (readonly, assign, atomic) INMediaDestinationType mediaDestinationType;
@property (readonly, copy, atomic, nullable) NSString *playlistName;
@end

#ifdef __cplusplus
}
#endif
