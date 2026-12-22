#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNTechnique.h>

@class SCNCameraController;
typedef NSString *SCNViewOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferredRenderingAPIKey API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferredDeviceKey API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferLowPowerDeviceKey API_AVAILABLE(macos(10.11), ios(9.0));

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNCameraControlConfiguration <NSObject>
@property (assign, nonatomic) BOOL autoSwitchToFreeCamera;
@property (assign, nonatomic) BOOL allowsTranslation;
@property (assign, nonatomic) CGFloat flyModeVelocity;
@property (assign, nonatomic) CGFloat panSensitivity;
@property (assign, nonatomic) CGFloat truckSensitivity;
@property (assign, nonatomic) CGFloat rotationSensitivity;
@end

__attribute__((visibility("default")))
@interface SCNView : NSView <SCNSceneRenderer, SCNTechniqueSupport>
- (nonnull instancetype)initWithFrame:(NSRect)frame options:(nullable NSDictionary<NSString *,id> *)options;
@property (retain, nonatomic, nullable) SCNScene *scene;
@property (assign, nonatomic) BOOL rendersContinuously;
@property (copy, nonatomic) NSColor * _Nonnull backgroundColor;
@property (nonatomic) BOOL allowsCameraControl;
@property (readonly, nonatomic) id<SCNCameraControlConfiguration> _Nonnull cameraControlConfiguration API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, nonnull) SCNCameraController *defaultCameraController API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (nonnull NSImage *)snapshot API_AVAILABLE(macos(10.10));
- (void)play:(nullable id)sender __attribute__((ibaction));
- (void)pause:(nullable id)sender __attribute__((ibaction));
- (void)stop:(nullable id)sender __attribute__((ibaction));
@property (nonatomic) NSInteger preferredFramesPerSecond API_AVAILABLE(macos(10.12));
@property BOOL drawableResizesAsynchronously API_AVAILABLE(macos(10.15));
@property (retain, nonatomic, nullable) NSOpenGLContext *openGLContext API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
@property (nonatomic) SCNAntialiasingMode antialiasingMode API_AVAILABLE(macos(10.10));
@property (retain, nonatomic, nullable) NSOpenGLPixelFormat *pixelFormat API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
@end

// The names these had before.
#define SCNViewOptionPreferredRenderingAPI SCNPreferredRenderingAPIKey
#define SCNViewOptionPreferredDevice SCNPreferredDeviceKey
#define SCNViewOptionPreferLowPowerDevice SCNPreferLowPowerDeviceKey

#ifdef __cplusplus
}
#endif
