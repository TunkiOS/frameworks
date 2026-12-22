#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLFunctionDescriptor.h>

@protocol MTLDevice;
@protocol MTLFunction;
@protocol MTLLibrary;
@class MTLCompileOptions;
@class MTLFunctionConstantValues;
@class MTLIntersectionFunctionDescriptor;
@protocol MTLDynamicLibrary;
@class MTLRenderPipelineReflection;
@class MTLComputePipelineReflection;
@protocol MTLRenderPipelineState;
@protocol MTLComputePipelineState;
typedef MTLRenderPipelineReflection * _Nullable MTLAutoreleasedRenderPipelineReflection;
typedef MTLComputePipelineReflection * _Nullable MTLAutoreleasedComputePipelineReflection;
typedef void (^MTLNewLibraryCompletionHandler)(id<MTLLibrary> _Nullable __strong, NSError * _Nullable);
typedef void (^MTLNewRenderPipelineStateCompletionHandler)(id<MTLRenderPipelineState> _Nullable __strong, NSError * _Nullable);
typedef void (^MTLNewRenderPipelineStateWithReflectionCompletionHandler)(id<MTLRenderPipelineState> _Nullable __strong, MTLRenderPipelineReflection * _Nullable_result __strong, NSError * _Nullable);
typedef void (^MTLNewComputePipelineStateCompletionHandler)(id<MTLComputePipelineState> _Nullable __strong, NSError * _Nullable);
typedef void (^MTLNewComputePipelineStateWithReflectionCompletionHandler)(id<MTLComputePipelineState> _Nullable __strong, MTLComputePipelineReflection * _Nullable_result __strong, NSError * _Nullable);
typedef void (^MTLNewDynamicLibraryCompletionHandler)(id<MTLDynamicLibrary> _Nullable __strong, NSError * _Nullable);
@protocol MTLArgumentEncoder;
typedef MTLArgument * _Nullable MTLAutoreleasedArgument API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLPatchType : NSUInteger;
typedef enum MTLPatchType MTLPatchType;

enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLPatchType : NSUInteger {
    MTLPatchTypeNone = 0,
    MTLPatchTypeTriangle = 1,
    MTLPatchTypeQuad = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexAttribute : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) NSUInteger attributeIndex;
@property (readonly) MTLDataType attributeType API_AVAILABLE(ios(8.3), macos(10.11));
@property (readonly, getter=isActive) BOOL active;
@property (readonly, getter=isPatchData) BOOL patchData API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly, getter=isPatchControlPointData) BOOL patchControlPointData API_AVAILABLE(ios(10.0), macos(10.12));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLAttribute : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) NSUInteger attributeIndex;
@property (readonly) MTLDataType attributeType;
@property (readonly, getter=isActive) BOOL active;
@property (readonly, getter=isPatchData) BOOL patchData API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly, getter=isPatchControlPointData) BOOL patchControlPointData API_AVAILABLE(ios(10.0), macos(10.12));
@end

enum __attribute__((enum_extensibility(open))) MTLFunctionType : NSUInteger;
typedef enum MTLFunctionType MTLFunctionType;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLFunctionType : NSUInteger {
    MTLFunctionTypeVertex = 1,
    MTLFunctionTypeFragment = 2,
    MTLFunctionTypeKernel = 3,
    MTLFunctionTypeVisible API_AVAILABLE(macos(11.0), ios(14.0)) = 5,
    MTLFunctionTypeIntersection API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 6,
    MTLFunctionTypeMesh API_AVAILABLE(macos(13.0), ios(16.0)) = 7,
    MTLFunctionTypeObject API_AVAILABLE(macos(13.0), ios(16.0)) = 8
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLFunctionConstant : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) MTLDataType type;
@property (readonly) NSUInteger index;
@property (readonly) BOOL required;
@end

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLFunction <NSObject>
@property (copy, atomic, nullable) NSString *label API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) MTLFunctionType functionType;
@property (readonly) MTLPatchType patchType API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) NSInteger patchControlPointCount API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly, nullable) NSArray<MTLVertexAttribute *> *vertexAttributes;
@property (readonly, nullable) NSArray<MTLAttribute *> *stageInputAttributes API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) NSString * _Nonnull name;
@property (readonly) NSDictionary<NSString *,MTLFunctionConstant *> * _Nonnull functionConstantsDictionary API_AVAILABLE(ios(10.0), macos(10.12));
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(10.13), ios(11.0));
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex reflection:(MTLAutoreleasedArgument * _Nullable)reflection API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
@property (readonly) MTLFunctionOptions options API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@end

enum __attribute__((enum_extensibility(open))) MTLLanguageVersion : NSUInteger;
typedef enum MTLLanguageVersion MTLLanguageVersion;

enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLLanguageVersion : NSUInteger {
    MTLLanguageVersion1_0 API_DEPRECATED("No longer supported.", ios(9.0, 16.0)) API_UNAVAILABLE(macos, macCatalyst) = (1 << 16),
    MTLLanguageVersion1_1 API_AVAILABLE(macos(10.11), ios(9.0)) = (1 << 16) + 1,
    MTLLanguageVersion1_2 API_AVAILABLE(macos(10.12), ios(10.0)) = (1 << 16) + 2,
    MTLLanguageVersion2_0 API_AVAILABLE(macos(10.13), ios(11.0)) = (2 << 16),
    MTLLanguageVersion2_1 API_AVAILABLE(macos(10.14), ios(12.0)) = (2 << 16) + 1,
    MTLLanguageVersion2_2 API_AVAILABLE(macos(10.15), ios(13.0)) = (2 << 16) + 2,
    MTLLanguageVersion2_3 API_AVAILABLE(macos(11.0), ios(14.0)) = (2 << 16) + 3,
    MTLLanguageVersion2_4 API_AVAILABLE(macos(12.0), ios(15.0)) = (2 << 16) + 4,
    MTLLanguageVersion3_0 API_AVAILABLE(macos(13.0), ios(16.0)) = (3 << 16) + 0,
    MTLLanguageVersion3_1 API_AVAILABLE(macos(14.0), ios(17.0)) = (3 << 16) + 1,
    MTLLanguageVersion3_2 API_AVAILABLE(macos(15.0), ios(18.0)) = (3 << 16) + 2,
    MTLLanguageVersion4_0 API_AVAILABLE(macos(26.0), ios(26.0)) = (4 << 16) + 0,
    MTLLanguageVersion4_1 API_AVAILABLE(macos(27.0), ios(27.0)) = (4 << 16) + 1
};
enum __attribute__((enum_extensibility(open))) MTLLibraryType : NSInteger;
typedef enum MTLLibraryType MTLLibraryType;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLLibraryType : NSInteger {
    MTLLibraryTypeExecutable = 0,
    MTLLibraryTypeDynamic = 1
};
enum __attribute__((enum_extensibility(open))) MTLLibraryOptimizationLevel : NSInteger;
typedef enum MTLLibraryOptimizationLevel MTLLibraryOptimizationLevel;

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLLibraryOptimizationLevel : NSInteger {
    MTLLibraryOptimizationLevelDefault = 0,
    MTLLibraryOptimizationLevelSize = 1
};
enum __attribute__((enum_extensibility(open))) MTLCompileSymbolVisibility : NSInteger;
typedef enum MTLCompileSymbolVisibility MTLCompileSymbolVisibility;

enum API_AVAILABLE(macos(13.3), ios(16.4)) MTLCompileSymbolVisibility : NSInteger {
    MTLCompileSymbolVisibilityDefault = 0,
    MTLCompileSymbolVisibilityHidden = 1
};
enum __attribute__((enum_extensibility(open))) MTLMathMode : NSInteger;
typedef enum MTLMathMode MTLMathMode;

enum MTLMathMode : NSInteger {
    MTLMathModeSafe = 0,
    MTLMathModeRelaxed = 1,
    MTLMathModeFast = 2
};
enum __attribute__((enum_extensibility(open))) MTLMathFloatingPointFunctions : NSInteger;
typedef enum MTLMathFloatingPointFunctions MTLMathFloatingPointFunctions;

enum MTLMathFloatingPointFunctions : NSInteger {
    MTLMathFloatingPointFunctionsFast = 0,
    MTLMathFloatingPointFunctionsPrecise = 1
};
enum __attribute__((enum_extensibility(open))) MTLFloatingPointConversionRoundingMode : NSInteger;
typedef enum MTLFloatingPointConversionRoundingMode MTLFloatingPointConversionRoundingMode;

enum MTLFloatingPointConversionRoundingMode : NSInteger {
    MTLFloatingPointConversionRoundingModeToNearestEven = 0,
    MTLFloatingPointConversionRoundingModeTowardZero = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLCompileOptions : NSObject <NSCopying>
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSObject *> *preprocessorMacros;
@property (readwrite, nonatomic) BOOL fastMathEnabled API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.11, 15.0));
@property (readwrite, nonatomic) MTLMathMode mathMode API_AVAILABLE(ios(18.0), macos(15.0));
@property (nonatomic) MTLMathFloatingPointFunctions mathFloatingPointFunctions API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLLanguageVersion languageVersion API_AVAILABLE(ios(9.0), macos(10.11));
@property (readwrite, nonatomic) MTLLibraryType libraryType API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, copy, nonatomic, nullable) NSString *installName API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLDynamicLibrary>> *libraries API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, nonatomic) BOOL preserveInvariance API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0));
@property (readwrite, nonatomic) MTLLibraryOptimizationLevel optimizationLevel API_AVAILABLE(ios(16.0), macos(13.0));
@property (readwrite, nonatomic) MTLCompileSymbolVisibility compileSymbolVisibility API_AVAILABLE(ios(16.4), macos(13.3));
@property (readwrite, nonatomic) BOOL allowReferencingUndefinedSymbols API_AVAILABLE(ios(16.4), macos(13.3));
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(16.4), macos(13.3));
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL enableLogging API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLFloatingPointConversionRoundingMode floatingPointConversionRoundingMode API_AVAILABLE(ios(27.0), macos(27.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLFunctionReflection : NSObject
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings;
@property (readonly, nullable) NSString *userAnnotation API_AVAILABLE(ios(26.0), macos(26.0));
@end

API_AVAILABLE(macos(10.11), ios(8.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLLibraryErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLLibraryError : NSUInteger;
typedef enum MTLLibraryError MTLLibraryError;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLLibraryError : NSUInteger {
    MTLLibraryErrorUnsupported = 1,
    MTLLibraryErrorInternal = 2,
    MTLLibraryErrorCompileFailure = 3,
    MTLLibraryErrorCompileWarning = 4,
    MTLLibraryErrorFunctionNotFound API_AVAILABLE(macos(10.12), ios(10.0)) = 5,
    MTLLibraryErrorFileNotFound API_AVAILABLE(macos(10.12), ios(10.0)) = 6
};

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLLibrary <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
- (nullable id<MTLFunction>)newFunctionWithName:(nonnull NSString *)functionName;
- (nullable id<MTLFunction>)newFunctionWithName:(nonnull NSString *)name constantValues:(nonnull MTLFunctionConstantValues *)constantValues error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12), ios(10.0));
- (void)newFunctionWithName:(nonnull NSString *)name constantValues:(nonnull MTLFunctionConstantValues *)constantValues completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0));
- (nullable MTLFunctionReflection *)reflectionForFunctionWithName:(nonnull NSString *)functionName API_AVAILABLE(macos(26.0), ios(26.0));
- (void)newFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLFunction>)newFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
- (void)newIntersectionFunctionWithDescriptor:(nonnull MTLIntersectionFunctionDescriptor *)descriptor completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLFunction>)newIntersectionFunctionWithDescriptor:(nonnull MTLIntersectionFunctionDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
@property (readonly) NSArray<NSString *> * _Nonnull functionNames;
@property (readonly) MTLLibraryType type API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly, nullable) NSString *installName API_AVAILABLE(ios(14.0), macos(11.0));
@end

#ifdef __cplusplus
}
#endif
