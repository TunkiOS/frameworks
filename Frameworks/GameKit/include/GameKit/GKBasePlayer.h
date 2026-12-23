#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A player.
API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0))
@interface GKBasePlayer : NSObject <NSCopying>
/// What tells a player from others, the older way.
@property (readonly, retain, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(10.0, 13.0), macos(10.12, 10.15), tvos(10.0, 13.0), watchos(3.0, 6.0), visionos(1.0, 1.0));
/// Their name for others.
@property (readonly, atomic, nullable) NSString *displayName;
@end

#ifdef __cplusplus
}
#endif
