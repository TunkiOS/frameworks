#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

@class MTRThreadOperationalDataset;

#ifdef __cplusplus
extern "C" {
#endif

extern const size_t MTRSizeThreadNetworkName __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern const size_t MTRSizeThreadExtendedPanId __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
extern const size_t MTRSizeThreadExtendedPANID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
extern const size_t MTRSizeThreadMasterKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern const size_t MTRSizeThreadPSKc __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern const size_t MTRSizeThreadPANID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRThreadOperationalDataset : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (instancetype _Nullable)initWithNetworkName:(nonnull NSString *)networkName extendedPANID:(nonnull NSData *)extendedPANID masterKey:(nonnull NSData *)masterKey PSKc:(nonnull NSData *)PSKc channelNumber:(nonnull NSNumber *)channelNumber panID:(nonnull NSData *)panID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (instancetype _Nullable)initWithData:(nonnull NSData *)data;
@property (readonly, copy, nonatomic) NSString * _Nonnull networkName;
@property (readonly, copy, nonatomic) NSData * _Nonnull extendedPANID;
@property (readonly, copy, nonatomic) NSData * _Nonnull masterKey;
@property (readonly, copy, nonatomic) NSData * _Nonnull PSKc;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull channelNumber API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, copy, nonatomic) NSData * _Nonnull panID;
- (nonnull NSData *)data;
@end

@interface MTRThreadOperationalDataset(Deprecated)
@property (readwrite, nonatomic) uint16_t channel API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable instancetype)initWithNetworkName:(nonnull NSString *)networkName extendedPANID:(nonnull NSData *)extendedPANID masterKey:(nonnull NSData *)masterKey PSKc:(nonnull NSData *)PSKc channel:(uint16_t)channel panID:(nonnull NSData *)panID __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
