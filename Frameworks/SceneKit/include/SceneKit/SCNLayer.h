#pragma once
#include <os/availability.h>
#import <QuartzCore/QuartzCore.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNTechnique.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A layer that shows a scene.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.8, 10.14)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos)
@interface SCNLayer : CAOpenGLLayer <SCNSceneRenderer, SCNTechniqueSupport>
/// The scene it shows.
@property (retain, nonatomic, nullable) SCNScene *scene;
@end

#ifdef __cplusplus
}
#endif
