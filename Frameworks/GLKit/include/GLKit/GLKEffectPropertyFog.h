#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKEffectProperty.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GLKFogMode : GLint;
typedef enum GLKFogMode GLKFogMode;

enum API_AVAILABLE(macos(10.8)) GLKFogMode : GLint {
    GLKFogModeExp = 0,
    GLKFogModeExp2,
    GLKFogModeLinear
};

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectPropertyFog : GLKEffectProperty {
@private
    GLboolean _enabled;
    GLint _mode;
    GLKVector4 _color;
    GLfloat _density;
    GLfloat _start;
    GLfloat _end;
}
@property (assign, nonatomic) GLboolean enabled;
@property (assign, nonatomic) GLint mode;
@property (assign, nonatomic) GLKVector4 color;
@property (assign, nonatomic) GLfloat density;
@property (assign, nonatomic) GLfloat start;
@property (assign, nonatomic) GLfloat end;
@end

#ifdef __cplusplus
}
#endif
