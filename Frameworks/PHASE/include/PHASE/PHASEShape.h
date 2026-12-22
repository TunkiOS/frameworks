#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIO.h>
#import <PHASE/PHASEMaterial.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("PHASEShape.Element")))
@interface PHASEShapeElement : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic, strong, nullable) PHASEMaterial *material;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEShape : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine mesh:(nonnull MDLMesh *)mesh __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine mesh:(nonnull MDLMesh *)mesh materials:(nonnull NSArray<PHASEMaterial *> *)materials;
@property (readonly, copy, nonatomic) NSArray<PHASEShapeElement *> * _Nonnull elements;
@end

#ifdef __cplusplus
}
#endif
