#pragma once
#include <os/availability.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKEffectProperty.h>
#import <GLKit/GLKMath.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectPropertyTransform : GLKEffectProperty {
@private
    GLKMatrix4 _modelviewMatrix;
    GLKMatrix4 _projectionMatrix;
    GLKMatrix3 _normalMatrix;
}
@property (assign, nonatomic) GLKMatrix4 modelviewMatrix;
@property (assign, nonatomic) GLKMatrix4 projectionMatrix;
@property (readonly, nonatomic) GLKMatrix3 normalMatrix;
@end

#ifdef __cplusplus
}
#endif
