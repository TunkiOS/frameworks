#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKPointOfInterestCategory.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKPointOfInterestFilter : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, class) MKPointOfInterestFilter * _Nonnull filterIncludingAllCategories;
@property (readonly, nonatomic, class) MKPointOfInterestFilter * _Nonnull filterExcludingAllCategories;
- (nonnull instancetype)initIncludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories __attribute__((objc_designated_initializer));
- (nonnull instancetype)initExcludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories __attribute__((objc_designated_initializer));
- (BOOL)includesCategory:(nonnull MKPointOfInterestCategory)category;
- (BOOL)excludesCategory:(nonnull MKPointOfInterestCategory)category;
@end

#ifdef __cplusplus
}
#endif
