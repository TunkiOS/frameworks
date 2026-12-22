#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRLocationCategory : NSInteger;
typedef enum SRLocationCategory SRLocationCategory;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRLocationCategory : NSInteger {
    SRLocationCategoryUnknown,
    SRLocationCategoryHome,
    SRLocationCategoryWork,
    SRLocationCategorySchool,
    SRLocationCategoryGym
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRVisit : NSObject
@property (readonly) CLLocationDistance distanceFromHome;
@property (readonly, strong) NSDateInterval * _Nonnull arrivalDateInterval;
@property (readonly, strong) NSDateInterval * _Nonnull departureDateInterval;
@property (readonly) SRLocationCategory locationCategory;
@property (readonly, strong) NSUUID * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
