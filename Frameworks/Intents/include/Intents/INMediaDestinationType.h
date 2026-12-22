#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaDestinationType : NSInteger;
typedef enum INMediaDestinationType INMediaDestinationType;

/// Where to add something.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaDestinationType : NSInteger {
    /// It isn't known.
    INMediaDestinationTypeUnknown = 0,
    /// Library.
    INMediaDestinationTypeLibrary,
    /// Playlist.
    INMediaDestinationTypePlaylist
};

#ifdef __cplusplus
}
#endif
