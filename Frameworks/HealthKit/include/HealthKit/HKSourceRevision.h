#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKSource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKSourceRevision : NSObject <NSSecureCoding, NSCopying>
@property (readonly) HKSource * _Nonnull source;
@property (readonly, nullable) NSString *version;
@property (readonly, copy, nullable) NSString *productType API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(13.0), watchos(4.0));
@property (readonly, assign) NSOperatingSystemVersion operatingSystemVersion API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(13.0), watchos(4.0));
- (nonnull instancetype)initWithSource:(nonnull HKSource *)source version:(nullable NSString *)version productType:(nullable NSString *)productType operatingSystemVersion:(NSOperatingSystemVersion)operatingSystemVersion API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
- (nonnull instancetype)initWithSource:(nonnull HKSource *)source version:(nullable NSString *)version;
- (nonnull instancetype)init __attribute__((unavailable));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKSourceRevisionAnyVersion API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKSourceRevisionAnyProductType API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const NSOperatingSystemVersion HKSourceRevisionAnyOperatingSystem API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
