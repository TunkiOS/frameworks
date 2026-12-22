// The constants ScreenCaptureKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ScreenCaptureKit/ScreenCaptureKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

NSErrorDomain _Nonnull const SCStreamErrorDomain = @"com.apple.ScreenCaptureKit.SCStreamErrorDomain";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoBoundingRect = @"SCStreamUpdateFrameBoundingRect";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoContentRect = @"SCStreamUpdateFrameContentRect";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoContentScale = @"SCStreamUpdateFrameContentScale";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoDirtyRects = @"SCStreamUpdateFrameDirtyRect";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoDisplayTime = @"SCStreamUpdateFrameDisplayTime";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoPresenterOverlayContentRect = @"SCStreamUpdateFramePresenterOverlayContentRect";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoScaleFactor = @"SCStreamUpdateFrameDisplayResolution";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoScreenRect = @"SCStreamUpdateFrameScreenRect";
const SCStreamFrameInfo _Nonnull SCStreamFrameInfoStatus = @"SCStreamUpdateFrameStatus";
const SCStreamFrameInfo SCStreamFrameInfoVideoOrientation = @"SCStreamUpdateFrameVideoOrientation";
