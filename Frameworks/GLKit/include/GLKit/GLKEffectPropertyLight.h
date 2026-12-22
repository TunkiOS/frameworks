#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKEffectProperty.h>
#import <GLKit/GLKEffectPropertyTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GLKLightingType : GLint;
typedef enum GLKLightingType GLKLightingType;

enum API_AVAILABLE(macos(10.8)) GLKLightingType : GLint {
    GLKLightingTypePerVertex,
    GLKLightingTypePerPixel
};

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectPropertyLight : GLKEffectProperty {
@private
    GLboolean _enabled;
    GLKVector4 _position;
    GLKVector4 _ambientColor;
    GLKVector4 _diffuseColor;
    GLKVector4 _specularColor;
    GLKVector3 _spotDirection;
    GLfloat _spotExponent;
    GLfloat _spotCutoff;
    GLfloat _constantAttenuation;
    GLfloat _linearAttenuation;
    GLfloat _quadraticAttenuation;
    GLKEffectPropertyTransform *_transform;
}
@property (assign, nonatomic) GLboolean enabled;
@property (assign, nonatomic) GLKVector4 position;
@property (assign, nonatomic) GLKVector4 ambientColor;
@property (assign, nonatomic) GLKVector4 diffuseColor;
@property (assign, nonatomic) GLKVector4 specularColor;
@property (assign, nonatomic) GLKVector3 spotDirection;
@property (assign, nonatomic) GLfloat spotExponent;
@property (assign, nonatomic) GLfloat spotCutoff;
@property (assign, nonatomic) GLfloat constantAttenuation;
@property (assign, nonatomic) GLfloat linearAttenuation;
@property (assign, nonatomic) GLfloat quadraticAttenuation;
@property (retain, nonatomic) GLKEffectPropertyTransform * _Nonnull transform;
@end

#ifdef __cplusplus
}
#endif
