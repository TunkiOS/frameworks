#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKEffectProperty.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectPropertyMaterial : GLKEffectProperty {
@private
    GLKVector4 _ambientColor;
    GLKVector4 _diffuseColor;
    GLKVector4 _specularColor;
    GLKVector4 _emissiveColor;
    GLfloat _shininess;
}
@property (assign, nonatomic) GLKVector4 ambientColor;
@property (assign, nonatomic) GLKVector4 diffuseColor;
@property (assign, nonatomic) GLKVector4 specularColor;
@property (assign, nonatomic) GLKVector4 emissiveColor;
@property (assign, nonatomic) GLfloat shininess;
@end

#ifdef __cplusplus
}
#endif
