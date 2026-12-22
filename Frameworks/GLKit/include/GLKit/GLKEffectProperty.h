#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GLKit/GLKitBase.h>
#import <GLKit/GLKMath.h>

#ifdef __cplusplus
extern "C" {
#endif

struct GLKEffectPropertyPrv;
typedef struct GLKEffectPropertyPrv *GLKEffectPropertyPrvPtr;

API_DEPRECATED("No longer supported.", macos(10.8, 10.14))
@interface GLKEffectProperty : NSObject {
@protected
    GLint _location;
    GLchar *_nameString;
    GLKEffectPropertyPrvPtr _prv;
}
@end

#ifdef __cplusplus
}
#endif
