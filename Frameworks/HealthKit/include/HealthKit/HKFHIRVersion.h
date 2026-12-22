#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKFHIRRelease.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKFHIRVersion : NSObject <NSCopying, NSSecureCoding>
@property (readonly, assign, nonatomic) NSInteger majorVersion;
@property (readonly, assign, nonatomic) NSInteger minorVersion;
@property (readonly, assign, nonatomic) NSInteger patchVersion;
@property (readonly, nonatomic, strong) HKFHIRRelease _Nonnull FHIRRelease;
@property (readonly, copy, nonatomic) NSString * _Nonnull stringRepresentation;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nullable instancetype)versionFromVersionString:(nonnull NSString *)versionString error:(NSError * _Nullable * _Nullable)errorOut;
+ (nonnull instancetype)primaryDSTU2Version;
+ (nonnull instancetype)primaryR4Version;
@end

#ifdef __cplusplus
}
#endif
