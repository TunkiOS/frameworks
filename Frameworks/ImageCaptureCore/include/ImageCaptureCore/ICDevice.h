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

/// What a device is.
enum API_AVAILABLE(macos(10.4), ios(13.0)) ICDeviceType : NSUInteger {
    /// A camera.
    ICDeviceTypeCamera = 1,
    /// A scanner.
    ICDeviceTypeScanner = 2
};
enum __attribute__((enum_extensibility(open))) ICDeviceLocationType : NSUInteger;
typedef enum ICDeviceLocationType ICDeviceLocationType;

/// Where a device is.
enum API_AVAILABLE(macos(10.4), ios(16.0)) ICDeviceLocationType : NSUInteger {
    /// At this computer.
    ICDeviceLocationTypeLocal = 256,
    /// At another computer that shares it.
    ICDeviceLocationTypeShared = 512,
    /// On the network.
    ICDeviceLocationTypeBonjour = 1024,
    /// Near, over Bluetooth.
    ICDeviceLocationTypeBluetooth = 2048
};
enum __attribute__((enum_extensibility(open))) ICDeviceTypeMask : NSUInteger;
typedef enum ICDeviceTypeMask ICDeviceTypeMask;

/// Which devices to look for.
enum API_AVAILABLE(macos(10.4), ios(15.2)) ICDeviceTypeMask : NSUInteger {
    /// Cameras.
    ICDeviceTypeMaskCamera = 1,
    /// Scanners.
    ICDeviceTypeMaskScanner = 2
};
enum __attribute__((enum_extensibility(open))) ICDeviceLocationTypeMask : NSUInteger;
typedef enum ICDeviceLocationTypeMask ICDeviceLocationTypeMask;

/// Where to look for devices.
enum API_AVAILABLE(macos(10.4), ios(15.2)) ICDeviceLocationTypeMask : NSUInteger {
    /// At this computer.
    ICDeviceLocationTypeMaskLocal = 256,
    /// At other computers that share them.
    ICDeviceLocationTypeMaskShared = 512,
    /// On the network.
    ICDeviceLocationTypeMaskBonjour = 1024,
    /// Near, over Bluetooth.
    ICDeviceLocationTypeMaskBluetooth = 2048,
    /// Everywhere but at this computer.
    ICDeviceLocationTypeMaskRemote = 65024
};
@class ICDevice;
@class ICCameraDevice;
@class NSError;
@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class NSData;
@class NSMutableDictionary<KeyType, ObjectType>;
/// How a device is connected.
typedef NSString *ICDeviceTransport __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
/// By USB.
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeUSB API_AVAILABLE(macos(10.4), ios(13.0));
/// By FireWire.
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeFireWire API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// By Bluetooth.
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeBluetooth API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// As a disk.
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeMassStorage API_AVAILABLE(macos(10.4), ios(13.0));
/// As a disk with the ExFAT format.
__attribute__((visibility("default"))) extern const ICDeviceTransport ICTransportTypeExFAT API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos);
/// Over the network.
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeTCPIP API_AVAILABLE(macos(10.4), ios(13.0));
/// By being near.
__attribute__((visibility("default"))) extern const ICDeviceTransport _Nonnull ICTransportTypeProximity API_AVAILABLE(macos(14.0), ios(17.0));
/// The name of something that a device tells of itself.
typedef NSString *ICDeviceStatus __attribute__((swift_wrapper(enum)));
/// What it tells, as a name.
__attribute__((visibility("default"))) extern const ICDeviceStatus _Nonnull ICStatusNotificationKey API_AVAILABLE(macos(10.4), ios(13.0));
/// What it tells, as a number.
__attribute__((visibility("default"))) extern const ICDeviceStatus ICStatusCodeKey API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// What it tells, as text for people.
__attribute__((visibility("default"))) extern const ICDeviceStatus ICLocalizedStatusNotificationKey API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The name of something that a device can do.
typedef NSString *ICDeviceCapability __attribute__((swift_wrapper(enum)));
/// The device can be ejected.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICDeviceCanEjectOrDisconnect API_AVAILABLE(macos(10.4), ios(13.0));
/// The name of an option for opening a device.
typedef NSString *ICSessionOptions __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
/// Whether files are listed by their dates.
__attribute__((visibility("default"))) extern const ICSessionOptions _Nonnull ICEnumerationChronologicalOrder API_AVAILABLE(macos(10.15), ios(13.0));
/// The name of a place that a device can be in.
typedef NSString *ICDeviceLocationOptions __attribute__((swift_wrapper(enum)));
/// Stands for a device on USB.
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionUSB API_AVAILABLE(macos(10.4), ios(16.0));
/// Stands for a device on FireWire.
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionFireWire API_AVAILABLE(macos(10.4), ios(16.0));
/// Stands for a device on Bluetooth.
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionBluetooth API_AVAILABLE(macos(10.4), ios(16.0));
/// Stands for a device that is a disk.
__attribute__((visibility("default"))) extern const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionMassStorage API_AVAILABLE(macos(10.4), ios(16.0));

/// A camera or scanner.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICDevice : NSObject
/// Follows the device.
@property (assign, readwrite, nonatomic, nullable) id<ICDeviceDelegate> delegate API_AVAILABLE(ios(13.0), macos(10.4));
/// What it is, and where.
@property (readonly, nonatomic) ICDeviceType type API_AVAILABLE(ios(13.0), macos(10.4));
/// What it can do.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull capabilities API_AVAILABLE(ios(13.0), macos(10.4));
/// Its name.
@property (readonly, copy, nonatomic, nullable) NSString *name API_AVAILABLE(ios(13.0), macos(10.4));
/// What kind of product it is, such as a phone.
@property (readonly, copy, nonatomic, nullable) NSString *productKind API_AVAILABLE(ios(13.0), macos(10.4));
/// Its icon.
@property (readonly, nonatomic, nullable) CGImageRef icon API_AVAILABLE(ios(13.0), macos(10.4));
/// The symbol for it.
@property (readonly, copy, nonatomic, nullable) NSString *systemSymbolName API_AVAILABLE(ios(15.2), macos(12.0));
/// How it is connected.
@property (readonly, copy, nonatomic, nullable) NSString *transportType API_AVAILABLE(ios(13.0), macos(10.4));
/// What tells it from others.
@property (readonly, copy, nonatomic, nullable) NSString *UUIDString API_AVAILABLE(ios(13.0), macos(10.4));
/// Where it is, for people.
@property (readonly, nonatomic, nullable) NSString *locationDescription API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Whether it is open.
@property (readonly, nonatomic) BOOL hasOpenSession API_AVAILABLE(ios(13.0), macos(10.4));
/// For the program to keep what it likes.
@property (readonly, nonatomic, nullable) NSMutableDictionary *userData API_AVAILABLE(ios(13.0), macos(10.4));
/// Where the program is that drives it.
@property (readonly, nonatomic) NSString *modulePath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The version of that program.
@property (readonly, nonatomic, nullable) NSString *moduleVersion API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Its serial number, if it has one.
@property (readonly, nonatomic, nullable) NSString *serialNumberString API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Where on USB it is.
@property (readonly, nonatomic) int usbLocationID API_AVAILABLE(ios(13.0), macos(10.4));
/// The number of its product on USB.
@property (readonly, nonatomic) int usbProductID API_AVAILABLE(ios(13.0), macos(10.4));
/// The number of its maker on USB.
@property (readonly, nonatomic) int usbVendorID API_AVAILABLE(ios(13.0), macos(10.4));
/// Opens it. The delegate is told.
- (void)requestOpenSession API_AVAILABLE(macos(10.4), ios(13.0));
/// Closes it. The delegate is told.
- (void)requestCloseSession API_AVAILABLE(macos(10.4), ios(13.0));
/// Ejects it.
- (void)requestEject API_AVAILABLE(macos(10.4), ios(13.0));
/// Opens it, and calls a block.
- (void)requestOpenSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Closes it, and calls a block.
- (void)requestCloseSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Ejects it, and calls a block.
- (void)requestEjectWithCompletion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// The program to open when it is connected.
@property (readwrite, copy, nonatomic, nullable) NSString *autolaunchApplicationPath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Whether it is at another computer.
@property (readonly, getter=isRemote) BOOL remote API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// What tells it from others, even when it is connected again.
@property (readonly, nonatomic, nullable) NSString *persistentIDString API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Sends a message that only its driver knows.
- (void)requestSendMessage:(unsigned int)messageCode outData:(nonnull NSData *)data maxReturnedDataSize:(unsigned int)maxReturnedDataSize sendMessageDelegate:(nonnull id)sendMessageDelegate didSendMessageSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Ejects it. `requestEject` has taken its place.
- (void)requestEjectOrDisconnect API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
/// Asks other programs to let go of it.
- (void)requestYield API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
/// The processor that its driver is for.
@property (readonly) int moduleExecutableArchitecture API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
@end

/// Follows a device.
@protocol ICDeviceDelegate <NSObject>
/// It was closed, or couldn't be.
- (void)device:(nonnull ICDevice *)device didCloseSessionWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
/// It is gone.
- (void)didRemoveDevice:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
/// It was opened, or couldn't be.
- (void)device:(nonnull ICDevice *)device didOpenSessionWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
@optional
/// It can be used.
- (void)deviceDidBecomeReady:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
/// It has a new name.
- (void)deviceDidChangeName:(nonnull ICDevice *)device API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// It tells of itself.
- (void)device:(nonnull ICDevice *)device didReceiveStatusInformation:(nonnull NSDictionary<ICDeviceStatus,id> *)status API_AVAILABLE(macos(10.4), ios(13.0));
/// Something went wrong.
- (void)device:(nonnull ICDevice *)device didEncounterError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
/// It was ejected, or couldn't be.
- (void)device:(nonnull ICDevice *)device didEjectWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4), ios(13.0));
/// It is shared, or no longer is.
- (void)deviceDidChangeSharingState:(nonnull ICDevice *)device API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
