#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaReference : NSInteger;
typedef enum INMediaReference INMediaReference;

/// Something to play without a name.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaReference : NSInteger {
    /// It isn't known.
    INMediaReferenceUnknown = 0,
    /// What is playing now.
    INMediaReferenceCurrentlyPlaying,
    /// The user's own.
    INMediaReferenceMy API_AVAILABLE(ios(14.5), watchos(7.3), tvos(14.5)) API_UNAVAILABLE(macos)
};

#ifdef __cplusplus
}
#endif
