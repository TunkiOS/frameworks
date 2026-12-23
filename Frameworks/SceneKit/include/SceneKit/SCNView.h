#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNTechnique.h>

@class SCNCameraController;
/// How to make a view.
typedef NSString *SCNViewOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// What to draw with, if there is a choice.
__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferredRenderingAPIKey API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, macCatalyst, visionos);
/// The Metal device to draw with.
__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferredDeviceKey API_AVAILABLE(macos(10.11), ios(9.0));
/// Whether a slower device that needs less power is better.
__attribute__((visibility("default"))) extern const SCNViewOption _Nonnull SCNPreferLowPowerDeviceKey API_AVAILABLE(macos(10.11), ios(9.0));

/// How dragging moves a view's camera.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNCameraControlConfiguration <NSObject>
/// Whether the first drag leaves the scene's camera for a free one.
@property (assign, nonatomic) BOOL autoSwitchToFreeCamera;
/// Whether the camera can be moved, and not only turned.
@property (assign, nonatomic) BOOL allowsTranslation;
/// How fast it flies.
@property (assign, nonatomic) CGFloat flyModeVelocity;
/// How much a drag moves it up, down and sideways.
@property (assign, nonatomic) CGFloat panSensitivity;
/// How much a drag moves it forward and back.
@property (assign, nonatomic) CGFloat truckSensitivity;
/// How much a drag turns it.
@property (assign, nonatomic) CGFloat rotationSensitivity;
@end

/// A view that shows a scene.
__attribute__((visibility("default")))
@interface SCNView : NSView <SCNSceneRenderer, SCNTechniqueSupport>
/// Makes one.
- (nonnull instancetype)initWithFrame:(NSRect)frame options:(nullable NSDictionary<NSString *,id> *)options;
/// The scene it shows.
@property (retain, nonatomic, nullable) SCNScene *scene;
/// Whether it draws all the time, and not only when something changes.
@property (assign, nonatomic) BOOL rendersContinuously;
/// The color behind a scene that has no background.
@property (copy, nonatomic) NSColor * _Nonnull backgroundColor;
/// Whether dragging moves the camera.
@property (nonatomic) BOOL allowsCameraControl;
/// How dragging moves it.
@property (readonly, nonatomic) id<SCNCameraControlConfiguration> _Nonnull cameraControlConfiguration API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// What moves it.
@property (readonly, nonatomic, nonnull) SCNCameraController *defaultCameraController API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// An image of what it shows.
- (nonnull NSImage *)snapshot API_AVAILABLE(macos(10.10));
/// Starts the scene's time.
- (void)play:(nullable id)sender __attribute__((ibaction));
/// Stops the scene's time.
- (void)pause:(nullable id)sender __attribute__((ibaction));
/// Stops the scene's time and goes back to the start.
- (void)stop:(nullable id)sender __attribute__((ibaction));
/// How many frames a second it draws; 0 for as many as the screen has.
@property (nonatomic) NSInteger preferredFramesPerSecond API_AVAILABLE(macos(10.12));
/// Whether a new size may show a frame later.
@property BOOL drawableResizesAsynchronously API_AVAILABLE(macos(10.15));
/// Its OpenGL context, if it draws with that.
@property (retain, nonatomic, nullable) NSOpenGLContext *openGLContext API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
/// How edges are smoothed.
@property (nonatomic) SCNAntialiasingMode antialiasingMode API_AVAILABLE(macos(10.10));
/// The pixel format of its OpenGL context.
@property (retain, nonatomic, nullable) NSOpenGLPixelFormat *pixelFormat API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
@end

// The names these had before.
#define SCNViewOptionPreferredRenderingAPI SCNPreferredRenderingAPIKey
#define SCNViewOptionPreferredDevice SCNPreferredDeviceKey
#define SCNViewOptionPreferLowPowerDevice SCNPreferLowPowerDeviceKey

#ifdef __cplusplus
}
#endif
