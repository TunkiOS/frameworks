#pragma once
#include <os/availability.h>
#import <Photos/PHPhotoLibrary.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(15), tvos(15))
@interface PHCloudIdentifier : NSObject <NSSecureCoding>
@property (readonly, nonatomic, class) PHCloudIdentifier *notFoundIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos);
- (nullable instancetype)initWithArchivalStringValue:(nonnull NSString *)archivalString API_AVAILABLE(macos(15.2), ios(18.2), tvos(18.2), visionos(2.2));
@property (readonly, nonatomic) NSString * _Nonnull archivalStringValue API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), visionos(2.2));
- (nonnull instancetype)initWithStringValue:(nonnull NSString *)stringValue API_DEPRECATED("No longer supported.", macos(10.13, 27), ios(13, 27), tvos(13, 27), visionos(1, 27));
@property (readonly, nonatomic) NSString * _Nonnull stringValue API_DEPRECATED("No longer supported.", ios(13.0, 27.0), macos(10.13, 27.0), tvos(13.0, 27.0), visionos(1.0, 27.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(12), ios(15), tvos(15))
@interface PHCloudIdentifierMapping : NSObject
@property (readonly, nonatomic, nullable) PHCloudIdentifier *cloudIdentifier;
@property (readonly, nonatomic, nullable) NSError *error;
@end

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(12), ios(15), tvos(15))
@interface PHLocalIdentifierMapping : NSObject
@property (readonly, nonatomic, nullable) NSString *localIdentifier;
@property (readonly, nonatomic, nullable) NSError *error;
@end

@interface PHCloudIdentifier() <NSCopying>
@end

API_AVAILABLE(ios(15.0), macos(10.13), tvos(15.0))
@interface PHPhotoLibrary(CloudIdentifiers)
- (nonnull NSDictionary<PHCloudIdentifier *,PHLocalIdentifierMapping *> *)localIdentifierMappingsForCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers API_AVAILABLE(macos(12), ios(15), tvos(15)) __attribute__((swift_private));
- (nonnull NSDictionary<PHCloudIdentifier *,PHLocalIdentifierMapping *> *)localIdentifierMappingsForSyncedCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) __attribute__((swift_private));
- (nonnull NSDictionary<NSString *,PHCloudIdentifierMapping *> *)cloudIdentifierMappingsForLocalIdentifiers:(nonnull NSArray<NSString *> *)localIdentifiers API_AVAILABLE(macos(12), ios(15), tvos(15)) __attribute__((swift_private));
- (nonnull NSArray<NSString *> *)localIdentifiersForCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers API_DEPRECATED("No longer supported.", macos(10.13, 12)) API_UNAVAILABLE(ios, macCatalyst, tvos);
- (nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiersForLocalIdentifiers:(nonnull NSArray<NSString *> *)localIdentifiers API_DEPRECATED("No longer supported.", macos(10.13, 12)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@end

extern NSString *const PHLocalIdentifierNotFound API_DEPRECATED("No longer supported.", macos(10.13, 12)) API_UNAVAILABLE(ios, macCatalyst, tvos);

#ifdef __cplusplus
}
#endif
