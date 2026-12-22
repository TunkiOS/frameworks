#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLTransform.h>

@protocol MDLTransformComponent;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLObject : NSObject <MDLNamed>
@property (readonly, copy, nonatomic) NSArray<id<MDLComponent>> * _Nonnull components;
- (void)setComponent:(nonnull id<MDLComponent>)component forProtocol:(nonnull Protocol *)protocol;
- (nullable id<MDLComponent>)componentConformingToProtocol:(nonnull Protocol *)protocol;
- (nullable id<MDLComponent>)objectForKeyedSubscript:(nonnull Protocol *)key;
- (void)setObject:(nullable id<MDLComponent>)obj forKeyedSubscript:(nonnull Protocol *)key;
@property (nonatomic, weak, nullable) MDLObject *parent;
@property (retain, nonatomic, nullable) MDLObject *instance;
@property (readonly, nonatomic) NSString * _Nonnull path;
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path;
- (void)enumerateChildObjectsOfClass:(nonnull Class)objectClass root:(nonnull MDLObject *)root usingBlock:(nonnull void (^)(MDLObject * _Nonnull __strong, BOOL * _Nonnull))block stopPointer:(nonnull BOOL *)stopPointer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@property (retain, nonatomic, nullable) id<MDLTransformComponent> transform;
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull children;
@property (nonatomic) BOOL hidden;
- (void)addChild:(nonnull MDLObject *)child;
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLObjectContainer : NSObject <MDLObjectContainerComponent>
@end

#ifdef __cplusplus
}
#endif
