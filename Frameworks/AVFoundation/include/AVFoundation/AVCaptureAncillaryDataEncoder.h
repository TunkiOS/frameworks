#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// What can be stored beside pictures.
typedef NSString *AVCaptureAncillaryDataUserKey __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// The key of the RDD18 instance UID.
extern const AVCaptureAncillaryDataUserKey _Nonnull AVCaptureAncillaryDataUserKeyRDD18InstanceUID API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// The key of the RDD18 UDAM set version.
extern const AVCaptureAncillaryDataUserKey _Nonnull AVCaptureAncillaryDataUserKeyRDD18UDAMSetVersion API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// The key of the RDD18 user items.
extern const AVCaptureAncillaryDataUserKey _Nonnull AVCaptureAncillaryDataUserKeyRDD18UserItems API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureAncillaryDataEncoder : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (readonly, nonatomic) NSDictionary<AVCaptureAncillaryDataUserKey,id> * _Nonnull currentUserDefinedAncillaryData;
@property (readonly, nonatomic) int16_t userDefinedAncillaryDataSizeRemaining;
- (void)setUserInstanceUID:(nonnull NSUUID *)uuid forUserUDAMVersion:(nonnull NSNumber *)version;
- (BOOL)setRDD18AncillaryData:(nonnull NSData *)data forTag:(uint16_t)tag error:(NSError * _Nullable * _Nullable)error;
- (BOOL)setRDD18AncillaryDataString:(nonnull NSString *)string forTag:(uint16_t)tag error:(NSError * _Nullable * _Nullable)error;
- (void)removeRDD18AncillaryDataForTag:(uint16_t)tag;
@end

#ifdef __cplusplus
}
#endif
