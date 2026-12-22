#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLPlacemark.h>

@class CNPostalAddress;

@interface CLPlacemark(INIntentsAdditions)
+ (nonnull instancetype)placemarkWithLocation:(nonnull CLLocation *)location name:(nullable NSString *)name postalAddress:(nullable CNPostalAddress *)postalAddress API_AVAILABLE(ios(10.0), watchos(3.2), macos(11.0)) API_UNAVAILABLE(tvos);
@end
