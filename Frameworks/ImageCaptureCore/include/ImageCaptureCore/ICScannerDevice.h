#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICDevice.h>
#import <ImageCaptureCore/ICScannerFunctionalUnits.h>
#import <ImageCaptureCore/ICScannerBandData.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The button that scans was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The button that sends mail was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeMail API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The button that copies was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeCopy API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The button for the web was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeWeb API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The button that prints was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypePrint API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The button that sends the image was pressed.
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeTransfer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The scanner is warming up.
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusWarmingUp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The scanner is warm.
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusWarmUpDone API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The scanner wants to scan an overview.
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusRequestsOverviewScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
enum __attribute__((enum_extensibility(open))) ICScannerTransferMode : NSUInteger;
typedef enum ICScannerTransferMode ICScannerTransferMode;

/// How an image gets from the scanner to the program.
enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios) ICScannerTransferMode : NSUInteger {
    /// As a file.
    ICScannerTransferModeFileBased = 0,
    /// Some rows at a time.
    ICScannerTransferModeMemoryBased = 1
};
@class ICScannerDevice;

/// Follows a scanner.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@protocol ICScannerDeviceDelegate <ICDeviceDelegate>
@optional
/// Another program has let go of it.
- (void)scannerDeviceDidBecomeAvailable:(nonnull ICScannerDevice *)scanner API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Another part was chosen, or couldn't be.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didSelectFunctionalUnit:(nonnull ICScannerFunctionalUnit *)functionalUnit error:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// An image is in a file, with data about it.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToURL:(nonnull NSURL *)url data:(nonnull NSData *)data API_DEPRECATED("No longer supported.", macos(10.6, 10.7)) API_UNAVAILABLE(ios);
/// An image is in a file.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
/// Some rows are here.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToBandData:(nonnull ICScannerBandData *)data API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
/// The overview is here, or can't be scanned.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didCompleteOverviewScanWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The scan has ended.
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didCompleteScanWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

/// A scanner.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerDevice : ICDevice
/// The parts that it has.
@property (readonly) NSArray<NSNumber *> *availableFunctionalUnitTypes API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The part that is used.
@property (readonly) ICScannerFunctionalUnit *selectedFunctionalUnit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How the image gets to the program.
@property ICScannerTransferMode transferMode API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many bytes to send at once, at most.
@property UInt32 maxMemoryBandSize API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The folder for files.
@property (retain) NSURL *downloadsDirectory API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The name for files.
@property (copy) NSString *documentName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The type of files.
@property (copy) NSString *documentUTI API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// The name to use if it wants one.
@property (copy) NSString *defaultUsername API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Opens it with a name and password.
- (void)requestOpenSessionWithCredentials:(nonnull NSString *)username password:(nonnull NSString *)password API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Uses another part. The delegate is told.
- (void)requestSelectFunctionalUnit:(ICScannerFunctionalUnitType)type API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Scans the whole area roughly.
- (void)requestOverviewScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Scans.
- (void)requestScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Stops scanning.
- (void)cancelScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
