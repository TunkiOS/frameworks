#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <ImageCaptureCore/ImageCaptureCore.h>
#import <ImageKit/ImageKitBase.h>

@class IKDeviceBrowserView;

@protocol IKDeviceBrowserViewDelegate
- (void)deviceBrowserView:(IKDeviceBrowserView *)deviceBrowserView selectionDidChange:(ICDevice *)device;
@optional
- (void)deviceBrowserView:(IKDeviceBrowserView *)deviceBrowserView didEncounterError:(NSError *)error;
@end

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) IKDeviceBrowserViewDisplayMode : NSInteger;
typedef enum IKDeviceBrowserViewDisplayMode IKDeviceBrowserViewDisplayMode;

enum IKDeviceBrowserViewDisplayMode : NSInteger {
    IKDeviceBrowserViewDisplayModeTable,
    IKDeviceBrowserViewDisplayModeOutline,
    IKDeviceBrowserViewDisplayModeIcon
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface IKDeviceBrowserView : NSView {
@private
    id _privateData;
}
@property (assign) id<IKDeviceBrowserViewDelegate> delegate;
@property BOOL displaysLocalCameras;
@property BOOL displaysNetworkCameras;
@property BOOL displaysLocalScanners;
@property BOOL displaysNetworkScanners;
@property IKDeviceBrowserViewDisplayMode mode;
@property (readonly) ICDevice *selectedDevice;
@end

#ifdef __cplusplus
}
#endif
