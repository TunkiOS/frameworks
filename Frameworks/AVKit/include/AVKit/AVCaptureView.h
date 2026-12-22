#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>

@protocol AVCaptureViewDelegate;
@class AVCaptureView;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCaptureViewControlsStyle : NSInteger;
typedef enum AVCaptureViewControlsStyle AVCaptureViewControlsStyle;

enum API_AVAILABLE(macos(10.10)) AVCaptureViewControlsStyle : NSInteger {
    AVCaptureViewControlsStyleInline,
    AVCaptureViewControlsStyleFloating,
    AVCaptureViewControlsStyleInlineDeviceSelection,
    AVCaptureViewControlsStyleDefault = AVCaptureViewControlsStyleInline
};

API_AVAILABLE(macos(10.10))
@interface AVCaptureView : NSView
@property (readonly, nullable) AVCaptureSession *session;
- (void)setSession:(nullable AVCaptureSession *)session showVideoPreview:(BOOL)showVideoPreview showAudioPreview:(BOOL)showAudioPreview;
@property (readonly, nullable) AVCaptureFileOutput *fileOutput;
@property (weak, nullable) id<AVCaptureViewDelegate> delegate;
@property AVCaptureViewControlsStyle controlsStyle;
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@end

@protocol AVCaptureViewDelegate <NSObject>
- (void)captureView:(nonnull AVCaptureView *)captureView startRecordingToFileOutput:(nonnull AVCaptureFileOutput *)fileOutput;
@end

#ifdef __cplusplus
}
#endif
