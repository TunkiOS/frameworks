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

/// Shows what a capture session sees. There are no controls here.
API_AVAILABLE(macos(10.10))
@interface AVCaptureView : NSView
/// The session that was set.
@property (readonly, nullable) AVCaptureSession *session;
/// Sets the session, and whether what it sees is shown. What it hears isn't played here.
- (void)setSession:(nullable AVCaptureSession *)session showVideoPreview:(BOOL)showVideoPreview showAudioPreview:(BOOL)showAudioPreview;
/// What the session records files with, if it has such an output.
@property (readonly, nullable) AVCaptureFileOutput *fileOutput;
/// What starts a recording.
@property (weak, nullable) id<AVCaptureViewDelegate> delegate;
/// How the controls look. It is only kept here.
@property AVCaptureViewControlsStyle controlsStyle;
/// How the picture fits the view.
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@end

/// What starts a recording.
@protocol AVCaptureViewDelegate <NSObject>
/// What the session records files with, if it has such an output.
- (void)captureView:(nonnull AVCaptureView *)captureView startRecordingToFileOutput:(nonnull AVCaptureFileOutput *)fileOutput;
@end

#ifdef __cplusplus
}
#endif
