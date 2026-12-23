#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#if TARGET_OS_IPHONE
#import <OpenGLES/ES2/gl.h>
#else
#import <OpenGL/gl3.h>
#endif
#import <GLKit/GLKEffectProperty.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GLKTextureTarget : GLenum;
typedef enum GLKTextureTarget GLKTextureTarget;

enum API_AVAILABLE(macos(10.8)) GLKTextureTarget : GLenum {
    GLKTextureTarget2D = 3553,
    GLKTextureTargetCubeMap = 34067,
    GLKTextureTargetCt = 2
};
enum __attribute__((enum_extensibility(open))) GLKTextureEnvMode : GLint;
typedef enum GLKTextureEnvMode GLKTextureEnvMode;

enum API_AVAILABLE(macos(10.8)) GLKTextureEnvMode : GLint {
    GLKTextureEnvModeReplace,
    GLKTextureEnvModeModulate,
    GLKTextureEnvModeDecal
};

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectPropertyTexture : GLKEffectProperty {
@protected
    GLboolean _enabled;
    GLuint _name;
    GLKTextureTarget _target;
    GLKTextureEnvMode _envMode;
}
@property (assign, nonatomic) GLboolean enabled;
@property (assign, nonatomic) GLuint name;
@property (assign, nonatomic) GLKTextureTarget target;
@property (assign, nonatomic) GLKTextureEnvMode envMode;
@end

#ifdef __cplusplus
}
#endif
