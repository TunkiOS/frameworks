#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSEntityIdentifier.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) FSContainerState : NSInteger;
typedef enum FSContainerState FSContainerState API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSContainerState : NSInteger {
    FSContainerStateNotReady = 0,
    FSContainerStateBlocked,
    FSContainerStateReady,
    FSContainerStateActive
};

@interface FSContainerStatus : NSObject <NSCopying>
@property (readonly) FSContainerState state;
@property (readonly, copy, nullable) NSError *status;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, class) FSContainerStatus * _Nonnull active;
+ (nonnull instancetype)activeWithStatus:(nonnull NSError *)errorStatus __attribute__((swift_name("active(status:)")));
+ (nonnull instancetype)blockedWithStatus:(nonnull NSError *)errorStatus __attribute__((swift_name("blocked(status:)")));
+ (nonnull instancetype)notReadyWithStatus:(nonnull NSError *)errorStatus __attribute__((swift_name("notReady(status:)")));
@property (readonly, class) FSContainerStatus * _Nonnull ready;
+ (nonnull instancetype)readyWithStatus:(nonnull NSError *)errorStatus __attribute__((swift_name("ready(status:)")));
@end

@class FSVolumeIdentifier;

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSContainerIdentifier : FSEntityIdentifier
@property (readonly, copy) FSVolumeIdentifier * _Nonnull volumeIdentifier;
@end

#ifdef __cplusplus
}
#endif
