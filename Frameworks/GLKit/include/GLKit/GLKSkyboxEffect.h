#pragma once
#include <os/availability.h>
#import <GLKit/GLKBaseEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKSkyboxEffect : NSObject <GLKNamedEffect> {
@private
    GLKVector3 _center;
    GLfloat _xSize;
    GLfloat _ySize;
    GLfloat _zSize;
    GLKEffectPropertyTexture *_textureCubeMap;
    GLKEffectPropertyTransform *_transform;
    NSString *_label;
}
- (void)prepareToDraw;
- (void)draw;
@property (assign, nonatomic) GLKVector3 center;
@property (assign, nonatomic) GLfloat xSize;
@property (assign, nonatomic) GLfloat ySize;
@property (assign, nonatomic) GLfloat zSize;
@property (readonly, nonatomic) GLKEffectPropertyTexture * _Nonnull textureCubeMap;
@property (readonly, nonatomic) GLKEffectPropertyTransform * _Nonnull transform;
@property (copy, nonatomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
