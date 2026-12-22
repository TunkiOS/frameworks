#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKEntity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKComponent : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic, weak, nullable) GKEntity *entity;
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
- (void)didAddToEntity;
- (void)willRemoveFromEntity;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKComponentSystem<ComponentType : GKComponent *> : NSObject <NSFastEnumeration>
@property (readonly, nonatomic) Class _Nonnull componentClass;
@property (readonly, retain, nonatomic) NSArray<ComponentType> * _Nonnull components;
- (nonnull ComponentType)objectAtIndexedSubscript:(NSUInteger)idx;
- (nonnull instancetype)initWithComponentClass:(nonnull Class)cls;
- (void)addComponent:(nonnull ComponentType)component;
- (void)addComponentWithEntity:(nonnull GKEntity *)entity;
- (void)removeComponentWithEntity:(nonnull GKEntity *)entity;
- (void)removeComponent:(nonnull ComponentType)component;
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
