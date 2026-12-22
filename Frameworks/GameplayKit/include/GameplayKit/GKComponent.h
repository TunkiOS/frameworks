#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKEntity;

#ifdef __cplusplus
extern "C" {
#endif

/// A part of what an entity is or can do. Programs make subclasses of it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKComponent : NSObject <NSCopying, NSSecureCoding>
/// The entity that the component was added to.
@property (readonly, nonatomic, weak, nullable) GKEntity *entity;
/// Does the work of one step, of a time in seconds. It does nothing unless a subclass overrides it.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
/// The component was added to its entity. Subclasses override it.
- (void)didAddToEntity;
/// The component is about to leave its entity. Subclasses override it.
- (void)willRemoveFromEntity;
@end

/// The components of one class from many entities, so that they can be updated together.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKComponentSystem<ComponentType : GKComponent *> : NSObject <NSFastEnumeration>
/// The class whose components the system takes.
@property (readonly, nonatomic) Class _Nonnull componentClass;
/// The components in the system, in the order they were added.
@property (readonly, retain, nonatomic) NSArray<ComponentType> * _Nonnull components;
/// The item at an index, for subscripts.
- (nonnull ComponentType)objectAtIndexedSubscript:(NSUInteger)idx;
/// Makes a system for the components of a class.
- (nonnull instancetype)initWithComponentClass:(nonnull Class)cls;
/// Adds a component. One of another class raises an exception.
- (void)addComponent:(nonnull ComponentType)component;
/// Adds the component of the system's class that an entity has, if it has one.
- (void)addComponentWithEntity:(nonnull GKEntity *)entity;
/// Removes the component that an entity has of the system's class.
- (void)removeComponentWithEntity:(nonnull GKEntity *)entity;
/// Removes a component.
- (void)removeComponent:(nonnull ComponentType)component;
/// Updates each component by a time in seconds.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
/// The class that stands for the type parameter of a generic class.
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
