#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <ImageCaptureCore/ImageCaptureCore.h>
#import <ImageKit/ImageKitBase.h>

@class IKCameraDeviceView;

@protocol IKCameraDeviceViewDelegate
@optional
- (void)cameraDeviceViewSelectionDidChange:(IKCameraDeviceView *)cameraDeviceView;
- (void)cameraDeviceView:(IKCameraDeviceView *)cameraDeviceView didDownloadFile:(ICCameraFile *)file location:(NSURL *)url fileData:(NSData *)data error:(NSError *)error;
- (void)cameraDeviceView:(IKCameraDeviceView *)cameraDeviceView didEncounterError:(NSError *)error;
@end

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) IKCameraDeviceViewDisplayMode : NSInteger;
typedef enum IKCameraDeviceViewDisplayMode IKCameraDeviceViewDisplayMode;

enum IKCameraDeviceViewDisplayMode : NSInteger {
    IKCameraDeviceViewDisplayModeNone = -1,
    IKCameraDeviceViewDisplayModeTable = 0,
    IKCameraDeviceViewDisplayModeIcon
};
enum __attribute__((enum_extensibility(closed))) IKCameraDeviceViewTransferMode : NSInteger;
typedef enum IKCameraDeviceViewTransferMode IKCameraDeviceViewTransferMode;

enum IKCameraDeviceViewTransferMode : NSInteger {
    IKCameraDeviceViewTransferModeFileBased = 0,
    IKCameraDeviceViewTransferModeMemoryBased
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface IKCameraDeviceView : NSView {
@private
    id _privateData;
}
@property (assign) id<IKCameraDeviceViewDelegate> delegate;
@property (assign) ICCameraDevice *cameraDevice;
@property IKCameraDeviceViewDisplayMode mode;
@property BOOL hasDisplayModeTable;
@property BOOL hasDisplayModeIcon;
@property (copy) NSString *downloadAllControlLabel;
@property (copy) NSString *downloadSelectedControlLabel;
@property NSUInteger iconSize;
@property IKCameraDeviceViewTransferMode transferMode;
@property BOOL displaysDownloadsDirectoryControl;
@property (retain) NSURL *downloadsDirectory;
@property BOOL displaysPostProcessApplicationControl;
@property (retain) NSURL *postProcessApplication;
@property (readonly) BOOL canRotateSelectedItemsLeft;
@property (readonly) BOOL canRotateSelectedItemsRight;
@property (readonly) BOOL canDeleteSelectedItems;
@property (readonly) BOOL canDownloadSelectedItems;
- (NSIndexSet *)selectedIndexes;
- (void)selectIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend;
- (void)rotateLeft:(id)sender __attribute__((ibaction));
- (void)rotateRight:(id)sender __attribute__((ibaction));
- (void)deleteSelectedItems:(id)sender __attribute__((ibaction));
- (void)downloadSelectedItems:(id)sender __attribute__((ibaction));
- (void)downloadAllItems:(id)sender __attribute__((ibaction));
- (void)setCustomIconSizeSlider:(NSSlider *)slider;
- (void)setCustomModeControl:(NSSegmentedControl *)control;
- (void)setCustomActionControl:(NSSegmentedControl *)control;
- (void)setCustomRotateControl:(NSSegmentedControl *)control;
- (void)setCustomDeleteControl:(NSSegmentedControl *)control;
- (void)setShowStatusInfoAsWindowSubtitle:(BOOL)value;
@end

#ifdef __cplusplus
}
#endif
