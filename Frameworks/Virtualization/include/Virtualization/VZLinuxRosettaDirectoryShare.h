#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDirectoryShare.h>
#import <Virtualization/VZLinuxRosettaCachingOptions.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

enum __attribute__((enum_extensibility(open))) VZLinuxRosettaAvailability : NSInteger;
typedef enum VZLinuxRosettaAvailability VZLinuxRosettaAvailability;

enum __attribute__((swift_name("VZLinuxRosettaAvailability"))) API_AVAILABLE(macos(13.0)) VZLinuxRosettaAvailability : NSInteger {
    VZLinuxRosettaAvailabilityNotSupported,
    VZLinuxRosettaAvailabilityNotInstalled,
    VZLinuxRosettaAvailabilityInstalled
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZLinuxRosettaDirectoryShare : VZDirectoryShare
- (nullable instancetype)initWithError:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_name("init()")));
+ (void)installRosettaWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@property (strong, nullable) VZLinuxRosettaCachingOptions *options __attribute__((swift_private)) API_AVAILABLE(macos(14.0));
@property (readonly, class) VZLinuxRosettaAvailability availability;
@end

#endif

#ifdef __cplusplus
}
#endif
