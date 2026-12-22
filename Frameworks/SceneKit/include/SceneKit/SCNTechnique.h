#pragma once
#include <os/availability.h>
#import <SceneKit/SCNShadable.h>
#import <SceneKit/SCNAnimation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNTechnique : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
+ (nullable SCNTechnique *)techniqueWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary;
+ (nullable SCNTechnique *)techniqueBySequencingTechniques:(nonnull NSArray<SCNTechnique *> *)techniques;
- (void)handleBindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull dictionaryRepresentation;
- (nullable id)objectForKeyedSubscript:(nonnull id)key API_AVAILABLE(macos(10.11), ios(9.0));
- (void)setObject:(nullable id)obj forKeyedSubscript:(nonnull id<NSCopying>)key API_AVAILABLE(macos(10.11), ios(9.0));
@property (nonatomic, strong, nullable) id<MTLLibrary> library API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0)) API_UNAVAILABLE(watchos);
@end

@protocol SCNTechniqueSupport <NSObject>
@property (copy, nonatomic, nullable) SCNTechnique *technique API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
