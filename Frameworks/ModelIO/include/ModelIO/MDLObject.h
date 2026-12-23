#pragma once
#include <os/availability.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLTransform.h>

@protocol MDLTransformComponent;

#ifdef __cplusplus
extern "C" {
#endif

/// Something in an asset. It can have others in it.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLObject : NSObject <MDLNamed>
/// What can be said about it.
@property (readonly, copy, nonatomic) NSArray<id<MDLComponent>> * _Nonnull components;
/// Says something about it.
- (void)setComponent:(nonnull id<MDLComponent>)component forProtocol:(nonnull Protocol *)protocol;
/// What was said about it, or nil.
- (nullable id<MDLComponent>)componentConformingToProtocol:(nonnull Protocol *)protocol;
/// What was said about it, for subscripts.
- (nullable id<MDLComponent>)objectForKeyedSubscript:(nonnull Protocol *)key;
/// Says something about it, for subscripts.
- (void)setObject:(nullable id<MDLComponent>)obj forKeyedSubscript:(nonnull Protocol *)key;
/// The object it is in, or nil.
@property (nonatomic, weak, nullable) MDLObject *parent;
/// The object it is a copy of, or nil.
@property (retain, nonatomic, nullable) MDLObject *instance;
/// The names on the way to it.
@property (readonly, nonatomic) NSString * _Nonnull path;
/// The object in it with a path.
- (nonnull MDLObject *)objectAtPath:(nonnull NSString *)path;
/// Calls a block for each object of a class.
- (void)enumerateChildObjectsOfClass:(nonnull Class)objectClass root:(nonnull MDLObject *)root usingBlock:(nonnull void (^)(MDLObject * _Nonnull __strong, BOOL * _Nonnull))block stopPointer:(nonnull BOOL *)stopPointer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Where it is in its parent.
@property (retain, nonatomic, nullable) id<MDLTransformComponent> transform;
/// What is in it.
@property (retain, nonatomic) id<MDLObjectContainerComponent> _Nonnull children;
/// Whether it isn't shown.
@property (nonatomic) BOOL hidden;
/// Puts an object into it.
- (void)addChild:(nonnull MDLObject *)child;
/// The smallest box with everything in it, at a time.
- (MDLAxisAlignedBoundingBox)boundingBoxAtTime:(NSTimeInterval)time;
@end

/// Holds the objects that are in another.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLObjectContainer : NSObject <MDLObjectContainerComponent>
@end

#ifdef __cplusplus
}
#endif
