#pragma once
#include <os/availability.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKObject.h>
#import <CoreLocation/CLLocation.h>

@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKStructuredLocation : EKObject <NSCopying>
+ (nonnull instancetype)locationWithTitle:(nonnull NSString *)title;
+ (nonnull instancetype)locationWithMapItem:(nonnull MKMapItem *)mapItem API_AVAILABLE(macos(10.11));
@property (nonatomic, strong, nullable) NSString *title;
@property (nonatomic, strong, nullable) CLLocation *geoLocation;
@property (nonatomic) double radius;
@end

#ifdef __cplusplus
}
#endif
