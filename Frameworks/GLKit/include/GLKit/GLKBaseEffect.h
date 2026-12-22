#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKNamedEffect.h>
#import <GLKit/GLKEffectPropertyTransform.h>
#import <GLKit/GLKEffectPropertyLight.h>
#import <GLKit/GLKEffectPropertyMaterial.h>
#import <GLKit/GLKEffectPropertyTexture.h>
#import <GLKit/GLKEffectPropertyFog.h>

@class GLKEffectPropertyTexture;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKBaseEffect : NSObject <GLKNamedEffect> {
@protected
    GLboolean _colorMaterialEnabled;
    GLboolean _fogEnabled;
    GLKEffectPropertyTransform *_transform;
    GLKLightingType _lightingType;
    GLKEffectPropertyLight *_light0;
    GLKEffectPropertyLight *_light1;
    GLKEffectPropertyLight *_light2;
    GLKEffectPropertyMaterial *_material;
    GLKEffectPropertyTexture *_texture2d0;
    GLKEffectPropertyTexture *_texture2d1;
    NSArray *_textureOrder;
    GLKVector4 _constantColor;
    GLKEffectPropertyFog *_fog;
    NSString *_label;
}
- (void)prepareToDraw;
@property (assign, nonatomic) GLboolean colorMaterialEnabled;
@property (assign, nonatomic) GLboolean lightModelTwoSided;
@property (assign, nonatomic) GLboolean useConstantColor;
@property (readonly, nonatomic) GLKEffectPropertyTransform * _Nonnull transform;
@property (readonly, nonatomic) GLKEffectPropertyLight * _Nonnull light0;
@property (readonly, nonatomic) GLKEffectPropertyLight * _Nonnull light1;
@property (readonly, nonatomic) GLKEffectPropertyLight * _Nonnull light2;
@property (assign, nonatomic) GLKLightingType lightingType;
@property (assign, nonatomic) GLKVector4 lightModelAmbientColor;
@property (readonly, nonatomic) GLKEffectPropertyMaterial * _Nonnull material;
@property (readonly, nonatomic) GLKEffectPropertyTexture * _Nonnull texture2d0;
@property (readonly, nonatomic) GLKEffectPropertyTexture * _Nonnull texture2d1;
@property (copy, nonatomic, nullable) NSArray<GLKEffectPropertyTexture *> *textureOrder;
@property (assign, nonatomic) GLKVector4 constantColor;
@property (readonly, nonatomic) GLKEffectPropertyFog * _Nonnull fog;
@property (copy, nonatomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
