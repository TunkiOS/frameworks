#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>
#import <Availability.h>
#import <AvailabilityMacros.h>
#import <AvailabilityVersions.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(macos, tvos, watchos) __attribute__((visibility("default")))
@interface MLModelCollectionEntry : NSObject
@property (readonly, nonatomic) NSString *modelIdentifier API_UNAVAILABLE(macos);
@property (readonly, nonatomic) NSURL *modelURL API_UNAVAILABLE(macos);
- (BOOL)isEqualToModelCollectionEntry:(nonnull MLModelCollectionEntry *)entry API_UNAVAILABLE(macos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
