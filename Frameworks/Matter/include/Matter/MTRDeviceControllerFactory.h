#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceController.h>

@protocol MTRStorage;
@protocol MTRPersistentStorageDelegate;
@protocol MTROTAProviderDelegate;
@protocol MTRKeypair;
@class MTRDeviceControllerStartupParams;
@class MTRFabricInfo;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRDeviceControllerFactoryParams : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, strong) id<MTRStorage> _Nonnull storage;
@property (nonatomic, strong, nullable) id<MTROTAProviderDelegate> otaProviderDelegate;
@property (copy, nonatomic, nullable) NSArray<MTRCertificateDERBytes> *productAttestationAuthorityCertificates;
@property (copy, nonatomic, nullable) NSArray<MTRCertificateDERBytes> *certificationDeclarationCertificates;
@property (copy, nonatomic, nullable) NSNumber *port;
@property (assign, nonatomic) BOOL shouldStartServer;
- (nonnull instancetype)initWithStorage:(nonnull id<MTRStorage>)storage;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRDeviceControllerFactory : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull MTRDeviceControllerFactory *)sharedInstance;
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (readonly, nonatomic, nullable) NSArray<MTRFabricInfo *> *knownFabrics;
- (BOOL)startControllerFactory:(nonnull MTRDeviceControllerFactoryParams *)startupParams error:(NSError * _Nullable * _Nullable)error;
- (void)stopControllerFactory;
- (MTRDeviceController * _Nullable)createControllerOnExistingFabric:(nonnull MTRDeviceControllerStartupParams *)startupParams error:(NSError * _Nullable * _Nullable)error;
- (MTRDeviceController * _Nullable)createControllerOnNewFabric:(nonnull MTRDeviceControllerStartupParams *)startupParams error:(NSError * _Nullable * _Nullable)error;
- (void)preWarmCommissioningSession __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) extern void MTRSetMessageReliabilityParameters(NSNumber * _Nullable idleRetransmitMs, NSNumber * _Nullable activeRetransmitMs, NSNumber * _Nullable activeThresholdMs, NSNumber * _Nullable additionalRetransmitDelayMs);

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRControllerFactoryParams : MTRDeviceControllerFactoryParams
@property (readonly, nonatomic, strong) id<MTRPersistentStorageDelegate> _Nonnull storageDelegate API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (assign, nonatomic) BOOL startServer API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSArray<NSData *> *paaCerts API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSArray<NSData *> *cdCerts API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRControllerFactory : NSObject
@property (readonly, nonatomic) BOOL isRunning;
+ (nonnull MTRControllerFactory *)sharedInstance;
- (BOOL)startup:(nonnull MTRControllerFactoryParams *)startupParams;
- (void)shutdown;
- (MTRDeviceController * _Nullable)startControllerOnExistingFabric:(nonnull MTRDeviceControllerStartupParams *)startupParams;
- (MTRDeviceController * _Nullable)startControllerOnNewFabric:(nonnull MTRDeviceControllerStartupParams *)startupParams;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
