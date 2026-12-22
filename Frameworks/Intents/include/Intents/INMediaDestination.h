#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMediaDestinationType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Where to add something to play.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaDestination : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// The user's library.
+ (nonnull instancetype)libraryDestination;
/// A playlist.
+ (nonnull instancetype)playlistDestinationWithName:(nonnull NSString *)playlistName;
/// The media destination type.
@property (readonly, assign, atomic) INMediaDestinationType mediaDestinationType;
/// The playlist name.
@property (readonly, copy, atomic, nullable) NSString *playlistName;
@end

#ifdef __cplusplus
}
#endif
