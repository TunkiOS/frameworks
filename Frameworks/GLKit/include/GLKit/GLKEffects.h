#pragma once
#include <os/availability.h>
#import <GLKit/GLKNamedEffect.h>
#import <GLKit/GLKBaseEffect.h>
#import <GLKit/GLKReflectionMapEffect.h>
#import <GLKit/GLKSkyboxEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GLKVertexAttrib : GLint;
typedef enum GLKVertexAttrib GLKVertexAttrib;

enum API_AVAILABLE(macos(10.8)) GLKVertexAttrib : GLint {
    GLKVertexAttribPosition,
    GLKVertexAttribNormal,
    GLKVertexAttribColor,
    GLKVertexAttribTexCoord0,
    GLKVertexAttribTexCoord1
};

#ifdef __cplusplus
}
#endif
