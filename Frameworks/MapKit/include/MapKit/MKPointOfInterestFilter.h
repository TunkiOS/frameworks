#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKPointOfInterestCategory.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Which points of interest to show or find.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKPointOfInterestFilter : NSObject <NSSecureCoding, NSCopying>
/// All of them.
@property (readonly, nonatomic, class) MKPointOfInterestFilter * _Nonnull filterIncludingAllCategories;
/// None of them.
@property (readonly, nonatomic, class) MKPointOfInterestFilter * _Nonnull filterExcludingAllCategories;
/// Only those of some kinds.
- (nonnull instancetype)initIncludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories __attribute__((objc_designated_initializer));
/// All but those of some kinds.
- (nonnull instancetype)initExcludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories __attribute__((objc_designated_initializer));
/// Whether those of a kind are shown.
- (BOOL)includesCategory:(nonnull MKPointOfInterestCategory)category;
/// Whether those of a kind are left out.
- (BOOL)excludesCategory:(nonnull MKPointOfInterestCategory)category;
@end

#ifdef __cplusplus
}
#endif
