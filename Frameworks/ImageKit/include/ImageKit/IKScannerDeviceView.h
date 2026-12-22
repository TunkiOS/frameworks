#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <ImageCaptureCore/ImageCaptureCore.h>
#import <ImageKit/ImageKitBase.h>

@class IKScannerDeviceView;

@protocol IKScannerDeviceViewDelegate
@optional
- (void)scannerDeviceView:(IKScannerDeviceView *)scannerDeviceView didScanToURL:(NSURL *)url fileData:(NSData *)data error:(NSError *)error;
- (void)scannerDeviceView:(IKScannerDeviceView *)scannerDeviceView didScanToURL:(NSURL *)url error:(NSError *)error;
- (void)scannerDeviceView:(IKScannerDeviceView *)scannerDeviceView didScanToBandData:(ICScannerBandData *)data scanInfo:(NSDictionary *)scanInfo error:(NSError *)error;
- (void)scannerDeviceView:(IKScannerDeviceView *)scannerDeviceView didEncounterError:(NSError *)error;
@end

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) IKScannerDeviceViewTransferMode : NSInteger;
typedef enum IKScannerDeviceViewTransferMode IKScannerDeviceViewTransferMode;

enum IKScannerDeviceViewTransferMode : NSInteger {
    IKScannerDeviceViewTransferModeFileBased = 0,
    IKScannerDeviceViewTransferModeMemoryBased
};
enum __attribute__((enum_extensibility(closed))) IKScannerDeviceViewDisplayMode : NSInteger;
typedef enum IKScannerDeviceViewDisplayMode IKScannerDeviceViewDisplayMode;

enum IKScannerDeviceViewDisplayMode : NSInteger {
    IKScannerDeviceViewDisplayModeNone = -1,
    IKScannerDeviceViewDisplayModeSimple,
    IKScannerDeviceViewDisplayModeAdvanced
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface IKScannerDeviceView : NSView {
@private
    id _privateData;
}
@property (assign) id<IKScannerDeviceViewDelegate> delegate;
@property (assign) ICScannerDevice *scannerDevice;
@property IKScannerDeviceViewDisplayMode mode;
@property BOOL hasDisplayModeSimple;
@property BOOL hasDisplayModeAdvanced;
@property IKScannerDeviceViewTransferMode transferMode;
@property (copy) NSString *scanControlLabel;
@property (copy) NSString *overviewControlLabel;
@property BOOL displaysDownloadsDirectoryControl;
@property (retain) NSURL *downloadsDirectory;
@property (copy) NSString *documentName;
@property BOOL displaysPostProcessApplicationControl;
@property (retain) NSURL *postProcessApplication;
@end

#ifdef __cplusplus
}
#endif
