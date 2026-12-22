#pragma once
#include <os/availability.h>
#import <GLKit/GLKBaseEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKReflectionMapEffect : GLKBaseEffect <GLKNamedEffect> {
@private
    GLKEffectPropertyTexture *_textureCubeMap;
    GLKMatrix3 _matrix;
}
- (void)prepareToDraw;
@property (readonly, nonatomic) GLKEffectPropertyTexture * _Nonnull textureCubeMap;
@property (assign, nonatomic) GLKMatrix3 matrix;
@end

#ifdef __cplusplus
}
#endif
