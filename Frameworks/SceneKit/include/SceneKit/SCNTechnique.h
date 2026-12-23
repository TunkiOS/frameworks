#pragma once
#include <os/availability.h>
#import <SceneKit/SCNShadable.h>
#import <SceneKit/SCNAnimation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How to draw in several passes. It is kept, and doesn't draw here.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNTechnique : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
/// Makes one from a description.
+ (nullable SCNTechnique *)techniqueWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary;
/// Makes one that does several, one after another.
+ (nullable SCNTechnique *)techniqueBySequencingTechniques:(nonnull NSArray<SCNTechnique *> *)techniques;
/// Keeps a block that gives a shader's symbol its value.
- (void)handleBindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block;
/// Its description.
@property (readonly) NSDictionary<NSString *,id> * _Nonnull dictionaryRepresentation;
/// The value of a symbol.
- (nullable id)objectForKeyedSubscript:(nonnull id)key API_AVAILABLE(macos(10.11), ios(9.0));
/// Sets the value of a symbol.
- (void)setObject:(nullable id)obj forKeyedSubscript:(nonnull id<NSCopying>)key API_AVAILABLE(macos(10.11), ios(9.0));
/// The Metal library with its functions.
@property (nonatomic, strong, nullable) id<MTLLibrary> library API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0)) API_UNAVAILABLE(watchos);
@end

/// What can be drawn in passes of the program's own.
@protocol SCNTechniqueSupport <NSObject>
/// How to draw in passes of the program's own. It is kept; the scene is drawn as usual.
@property (copy, nonatomic, nullable) SCNTechnique *technique API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
