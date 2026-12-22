#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNMaterial;
@class SCNNode;
@class SCNRenderer;
@class SCNProgram;
@protocol MTLLibrary;
@protocol SCNProgramDelegate;
@protocol SCNShadable;
typedef NSString *SCNShaderModifierEntryPoint __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNBufferFrequency : NSInteger;
typedef enum SCNBufferFrequency SCNBufferFrequency;

enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNBufferFrequency : NSInteger {
    SCNBufferFrequencyPerFrame = 0,
    SCNBufferFrequencyPerNode = 1,
    SCNBufferFrequencyPerShadable = 2
};

@protocol SCNBufferStream <NSObject>
- (void)writeBytes:(nonnull const void *)bytes length:(NSUInteger)length;
@end

typedef void (^SCNBufferBindingBlock)(id<SCNBufferStream> _Nonnull __strong, SCNNode * _Nonnull __strong, id<SCNShadable> _Nonnull __strong, SCNRenderer * _Nonnull);
typedef void (^SCNBindingBlock)(unsigned int, unsigned int, SCNNode * _Nullable __strong, SCNRenderer * _Nonnull);

@protocol SCNShadable <NSObject>
@optional
@property (retain, nonatomic, nullable) SCNProgram *program API_UNAVAILABLE(watchos);
- (void)handleBindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
- (void)handleUnbindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSDictionary<SCNShaderModifierEntryPoint,NSString *> *shaderModifiers API_AVAILABLE(macos(10.9));
@property (retain, nonatomic, nullable) NSNumber *minimumLanguageVersion API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@end

__attribute__((visibility("default"))) extern NSString *const SCNProgramMappingChannelKey API_UNAVAILABLE(watchos);

API_UNAVAILABLE(watchos) __attribute__((visibility("default")))
@interface SCNProgram : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)program;
@property (copy, nonatomic, nullable) NSString *vertexShader;
@property (copy, nonatomic, nullable) NSString *fragmentShader;
@property (copy, nonatomic, nullable) NSString *tessellationControlShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (copy, nonatomic, nullable) NSString *tessellationEvaluationShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (copy, nonatomic, nullable) NSString *geometryShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (copy, nonatomic, nullable) NSString *vertexFunctionName API_AVAILABLE(ios(9.0), macos(10.11));
@property (copy, nonatomic, nullable) NSString *fragmentFunctionName API_AVAILABLE(ios(9.0), macos(10.11));
- (void)handleBindingOfBufferNamed:(nonnull NSString *)name frequency:(SCNBufferFrequency)frequency usingBlock:(nonnull SCNBufferBindingBlock)block API_AVAILABLE(macos(10.11), ios(9.0));
@property (getter=isOpaque, nonatomic) BOOL opaque API_AVAILABLE(macos(10.10));
- (void)setSemantic:(nullable NSString *)semantic forSymbol:(nonnull NSString *)symbol options:(nullable NSDictionary<NSString *,id> *)options;
- (nullable NSString *)semanticForSymbol:(nonnull NSString *)symbol;
@property (assign, nonatomic, nullable) id<SCNProgramDelegate> delegate;
@property (retain, nonatomic, nullable) id<MTLLibrary> library API_AVAILABLE(ios(9.0), macos(10.11));
@end

API_UNAVAILABLE(watchos)
@protocol SCNProgramDelegate <NSObject>
@optional
- (BOOL)program:(nonnull SCNProgram *)program bindValueForSymbol:(nonnull NSString *)symbol atLocation:(unsigned int)location programID:(unsigned int)programID renderer:(nonnull SCNRenderer *)renderer API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
- (void)program:(nonnull SCNProgram *)program unbindValueForSymbol:(nonnull NSString *)symbol atLocation:(unsigned int)location programID:(unsigned int)programID renderer:(nonnull SCNRenderer *)renderer API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
- (void)program:(nonnull SCNProgram *)program handleError:(nonnull NSError *)error;
- (BOOL)programIsOpaque:(nonnull SCNProgram *)program API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
@end

__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointGeometry API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointSurface API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointLightingModel API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointFragment API_AVAILABLE(macos(10.9));

#ifdef __cplusplus
}
#endif
