#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

typedef NSString *SRDeviceUsageCategoryKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryGames API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryBusiness API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryWeather API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryUtilities API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryTravel API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategorySports API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategorySocialNetworking API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryReference API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryProductivity API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryPhotoAndVideo API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryNews API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryNavigation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryMusic API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryLifestyle API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryHealthAndFitness API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryFinance API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryEntertainment API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryEducation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryBooks API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryMedical API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryNewsstand API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryCatalogs API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryKids API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryMiscellaneous API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryFoodAndDrink API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryDeveloperTools API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryGraphicsAndDesign API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryShopping API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRDeviceUsageCategoryKey SRDeviceUsageCategoryStickers API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(watchos, tvos, macos)
@interface SRSupplementalCategory : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
