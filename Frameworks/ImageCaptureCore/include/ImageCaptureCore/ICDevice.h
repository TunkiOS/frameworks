#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <CoreGraphics/CGImage.h>

@protocol ICDeviceDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ICDeviceType : NSUInteger;
typedef enum ICDeviceType ICDeviceType;

enum API_AVAILABLE(macos(10.4), ios(13.0)) ICDeviceType : NSUInteger {
    ICDeviceTypeCamera = 1,
    ICDeviceTypeScanner = 2
};
enum __attribute__((enum_extensibility(open))) ICDeviceLocationType : NSUInteger;
typedef enum ICDeviceLocationType ICDeviceLocationType;

enum API_AVAILABLE(macos(10.4), ios(16.0)) ICDeviceLocationType : NSUInteger {
    ICDeviceLocationTypeLocal = 256,
    ICDeviceLocationTypeShared = 512,
    ICDeviceLocationTypeBonjour = 1024,
    ICDeviceLocationTypeBluetooth = 2048
};
enum __attribute__((enum_extensibility(open))) ICDeviceTypeMask : NSUInteger;
typedef enum ICDeviceTypeMask ICDeviceTypeMask;

enum API_AVAILABLE(macos(10.4), ios(15.2)) ICDeviceTypeMask : NSUInteger {
    ICDeviceTypeMaskCamera = 1,
    ICDeviceTypeMaskScanner = 2
};
enum __attribute__((enum_extensibility(open))) ICDeviceLocationTypeMask : NSUInteger;
typedef enum ICDeviceLocationTypeMask ICDeviceLocationTypeMask;

enum API_AVAILABLE(macos(10.4), ios(15.2)) ICDeviceLocationTypeMask : NSUInteger {
    ICDeviceLocationTypeMaskLocal = 256,
    ICDeviceLocationTypeMaskShared = 512,
    ICDeviceLocationTypeMaskBonjour = 1024,
    ICDeviceLocationTypeMaskBluetooth = 2048,
    ICDeviceLocationTypeMaskRemote = 65024
};
@class ICDevice;
@class ICCameraDevice;
@class NSError;
@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class NSData;
@class NSMutableDictionary<KeyType, ObjectType>;
typedef NSString *ICDeviceTransport __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeUSB API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeFireWire API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeBluetooth API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeMassStorage API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeExFAT API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeTCPIP API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeProximity API_AVAILABLE(macos(14.0), ios(17.0));
typedef NSString *ICDeviceStatus __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const ICDeviceStatus _Nonnull ICStatusNotificationKey API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceStatus ICStatusCodeKey API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern const ICDeviceStatus ICLocalizedStatusNotificationKey API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
typedef NSString *ICDeviceCapability __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICDeviceCanEjectOrDisconnect API_AVAILABLE(macos(10.4), ios(13.0));
typedef NSString *ICSessionOptions __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICSessionOptions _Nonnull ICEnumerationChronologicalOrder API_AVAILABLE(macos(10.15), ios(13.0));
typedef NSString *ICDeviceLocationOptions __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionUSB API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionFireWire API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionBluetooth API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionMassStorage API_AVAILABLE(macos(10.4), ios(16.0));

API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICDevice : NSObject
@property (assign, readwrite, nonatomic, nullable) id<ICDeviceDelegate> delegate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) ICDeviceType type API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull capabilities API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, copy, nonatomic, nullable) NSString *name API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, copy, nonatomic, nullable) NSString *productKind API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) CGImageRef icon API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, copy, nonatomic, nullable) NSString *systemSymbolName API_AVAILABLE(ios(15.2), macos(12.0));
@property (readonly, copy, nonatomic, nullable) NSString *transportType API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, copy, nonatomic, nullable) NSString *UUIDString API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *locationDescription API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic) BOOL hasOpenSession API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSMutableDictionary *userData API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) NSString *modulePath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, nullable) NSString *moduleVersion API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, nullable) NSString *serialNumberString API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic) int usbLocationID API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) int usbProductID API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) int usbVendorID API_AVAILABLE(ios(13.0), macos(10.4));
- (void)requestOpenSession API_AVAILABLE(macos(10.4), ios(13.0));
- (void)requestCloseSession API_AVAILABLE(macos(10.4), ios(13.0));
- (void)requestEject API_AVAILABLE(macos(10.4), ios(13.0));
- (void)requestOpenSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestCloseSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestEjectWithCompletion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
@property (readwrite, copy, nonatomic, nullable) NSString *autolaunchApplicationPath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, getter=isRemote) BOOL remote API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, nullable) NSString *persistentIDString API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestSendMessage:(unsigned int)messageCode outData:(nonnull NSData *)data maxReturnedDataSize:(unsigned int)maxReturnedDataSize sendMessageDelegate:(nonnull id)sendMessageDelegate didSendMessageSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestEjectOrDisconnect API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
- (void)requestYield API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
@property (readonly) int moduleExecutableArchitecture API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
@end

@protocol ICDeviceDelegate <NSObject>
- (void)device:(nonnull ICDevice *)device didCloseSessionWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
- (void)didRemoveDevice:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
- (void)device:(nonnull ICDevice *)device didOpenSessionWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
@optional
- (void)deviceDidBecomeReady:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
- (void)deviceDidChangeName:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)device:(nonnull ICDevice *)device didReceiveStatusInformation:(nonnull NSDictionary<ICDeviceStatus,id> *)status API_AVAILABLE(macos(10.4), ios(13.0));
- (void)device:(nonnull ICDevice *)device didEncounterError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
- (void)device:(nonnull ICDevice *)device didEjectWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
- (void)deviceDidChangeSharingState:(nonnull ICDevice *)device API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
