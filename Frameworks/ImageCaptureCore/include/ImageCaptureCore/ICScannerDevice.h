#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICDevice.h>
#import <ImageCaptureCore/ICScannerFunctionalUnits.h>
#import <ImageCaptureCore/ICScannerBandData.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const ICButtonTypeScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeMail API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeCopy API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeWeb API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICButtonTypePrint API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICButtonTypeTransfer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusWarmingUp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusWarmUpDone API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) extern NSString *const ICScannerStatusRequestsOverviewScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
enum __attribute__((enum_extensibility(open))) ICScannerTransferMode : NSUInteger;
typedef enum ICScannerTransferMode ICScannerTransferMode;

enum API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios) ICScannerTransferMode : NSUInteger {
    ICScannerTransferModeFileBased = 0,
    ICScannerTransferModeMemoryBased = 1
};
@class ICScannerDevice;

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@protocol ICScannerDeviceDelegate <ICDeviceDelegate>
@optional
- (void)scannerDeviceDidBecomeAvailable:(nonnull ICScannerDevice *)scanner API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didSelectFunctionalUnit:(nonnull ICScannerFunctionalUnit *)functionalUnit error:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToURL:(nonnull NSURL *)url data:(nonnull NSData *)data API_DEPRECATED("No longer supported.", macos(10.6, 10.7)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didScanToBandData:(nonnull ICScannerBandData *)data API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didCompleteOverviewScanWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)scannerDevice:(nonnull ICScannerDevice *)scanner didCompleteScanWithError:(NSError * _Nullable)error API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerDevice : ICDevice
@property (readonly) NSArray<NSNumber *> *availableFunctionalUnitTypes API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) ICScannerFunctionalUnit *selectedFunctionalUnit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property ICScannerTransferMode transferMode API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property UInt32 maxMemoryBandSize API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (retain) NSURL *downloadsDirectory API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (copy) NSString *documentName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (copy) NSString *documentUTI API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (copy) NSString *defaultUsername API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestOpenSessionWithCredentials:(nonnull NSString *)username password:(nonnull NSString *)password API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestSelectFunctionalUnit:(ICScannerFunctionalUnitType)type API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestOverviewScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)cancelScan API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
