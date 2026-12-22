#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Vision/VNGeometry.h>
#import <Vision/VNTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNRecognizedPoint3D : VNPoint3D
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) VNRecognizedPointKey _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
