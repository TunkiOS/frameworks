#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <TargetConditionals.h>
#import <AVKit/AVKitDefines.h>
#import <AVKit/AVKitCore.h>
#import <AVKit/AVPictureInPictureController.h>
#import <AVKit/AVPictureInPictureController_AVSampleBufferDisplayLayerSupport.h>
#import <AVKit/AVRoutePickerView.h>
#if TARGET_OS_OSX
#import <AVKit/AVCaptureView.h>
#import <AVKit/AVLegibleMediaOptionsMenuController.h>
#import <AVKit/AVPlayerView.h>
#else
#import <AVKit/AVError.h>
#import <AVKit/AVPictureInPictureController_VideoCallSupport.h>
#import <AVKit/AVLegibleMediaOptionsMenuController.h>
#import <AVKit/AVPlaybackUserInterfaceControllable.h>
#import <AVKit/AVPlayerViewController.h>
#endif
