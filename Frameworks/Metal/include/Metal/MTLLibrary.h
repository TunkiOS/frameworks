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
/// Gets the render pipeline reflection of something new.
typedef MTLRenderPipelineReflection * _Nullable MTLAutoreleasedRenderPipelineReflection;
/// Gets the compute pipeline reflection of something new.
typedef MTLComputePipelineReflection * _Nullable MTLAutoreleasedComputePipelineReflection;
/// Takes a new library, or an error.
typedef void (^MTLNewLibraryCompletionHandler)(id<MTLLibrary> _Nullable __strong, NSError * _Nullable);
/// Takes a new render pipeline state, or an error.
typedef void (^MTLNewRenderPipelineStateCompletionHandler)(id<MTLRenderPipelineState> _Nullable __strong, NSError * _Nullable);
/// Takes a new render pipeline state with reflection, or an error.
typedef void (^MTLNewRenderPipelineStateWithReflectionCompletionHandler)(id<MTLRenderPipelineState> _Nullable __strong, MTLRenderPipelineReflection * _Nullable_result __strong, NSError * _Nullable);
/// Takes a new compute pipeline state, or an error.
typedef void (^MTLNewComputePipelineStateCompletionHandler)(id<MTLComputePipelineState> _Nullable __strong, NSError * _Nullable);
/// Takes a new compute pipeline state with reflection, or an error.
typedef void (^MTLNewComputePipelineStateWithReflectionCompletionHandler)(id<MTLComputePipelineState> _Nullable __strong, MTLComputePipelineReflection * _Nullable_result __strong, NSError * _Nullable);
/// Takes a new dynamic library, or an error.
typedef void (^MTLNewDynamicLibraryCompletionHandler)(id<MTLDynamicLibrary> _Nullable __strong, NSError * _Nullable);
@protocol MTLArgumentEncoder;
/// Gets the argument of something new.
typedef MTLArgument * _Nullable MTLAutoreleasedArgument API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLPatchType : NSUInteger;
typedef enum MTLPatchType MTLPatchType;

/// The kinds of patches.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLPatchType : NSUInteger {
    /// Nothing.
    MTLPatchTypeNone = 0,
    /// Triangle.
    MTLPatchTypeTriangle = 1,
    /// Quad.
    MTLPatchTypeQuad = 2
};

/// What a function wants to know of each vertex.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexAttribute : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The attribute index.
@property (readonly) NSUInteger attributeIndex;
/// The attribute type.
@property (readonly) MTLDataType attributeType API_AVAILABLE(ios(8.3), macos(10.11));
/// Whether the function uses it.
@property (readonly, getter=isActive) BOOL active;
/// Whether this is so: patch data.
@property (readonly, getter=isPatchData) BOOL patchData API_AVAILABLE(ios(10.0), macos(10.12));
/// Whether this is so: patch control point data.
@property (readonly, getter=isPatchControlPointData) BOOL patchControlPointData API_AVAILABLE(ios(10.0), macos(10.12));
@end

/// What a function is given from outside.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLAttribute : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The attribute index.
@property (readonly) NSUInteger attributeIndex;
/// The attribute type.
@property (readonly) MTLDataType attributeType;
/// Whether the function uses it.
@property (readonly, getter=isActive) BOOL active;
/// Whether this is so: patch data.
@property (readonly, getter=isPatchData) BOOL patchData API_AVAILABLE(ios(10.0), macos(10.12));
/// Whether this is so: patch control point data.
@property (readonly, getter=isPatchControlPointData) BOOL patchControlPointData API_AVAILABLE(ios(10.0), macos(10.12));
@end

enum __attribute__((enum_extensibility(open))) MTLFunctionType : NSUInteger;
typedef enum MTLFunctionType MTLFunctionType;

/// What a function is for.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLFunctionType : NSUInteger {
    /// Vertex.
    MTLFunctionTypeVertex = 1,
    /// Fragment.
    MTLFunctionTypeFragment = 2,
    /// Kernel.
    MTLFunctionTypeKernel = 3,
    /// Visible.
    MTLFunctionTypeVisible API_AVAILABLE(macos(11.0), ios(14.0)) = 5,
    /// Intersection.
    MTLFunctionTypeIntersection API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 6,
    /// Mesh.
    MTLFunctionTypeMesh API_AVAILABLE(macos(13.0), ios(16.0)) = 7,
    /// Object.
    MTLFunctionTypeObject API_AVAILABLE(macos(13.0), ios(16.0)) = 8
};

/// A constant that can be set later.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLFunctionConstant : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The type.
@property (readonly) MTLDataType type;
/// The index.
@property (readonly) NSUInteger index;
/// Whether this is so: required.
@property (readonly) BOOL required;
@end

/// A function of a shader.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLFunction <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label API_AVAILABLE(ios(10.0), macos(10.12));
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The function type.
@property (readonly) MTLFunctionType functionType;
/// The patch type.
@property (readonly) MTLPatchType patchType API_AVAILABLE(ios(10.0), macos(10.12));
/// How many there are: patch control point.
@property (readonly) NSInteger patchControlPointCount API_AVAILABLE(ios(10.0), macos(10.12));
/// The vertex attributes.
@property (readonly, nullable) NSArray<MTLVertexAttribute *> *vertexAttributes;
/// The stage input attributes.
@property (readonly, nullable) NSArray<MTLAttribute *> *stageInputAttributes API_AVAILABLE(ios(10.0), macos(10.12));
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The function constants dictionary.
@property (readonly) NSDictionary<NSString *,MTLFunctionConstant *> * _Nonnull functionConstantsDictionary API_AVAILABLE(ios(10.0), macos(10.12));
/// Makes an argument encoder.
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(10.13), ios(11.0));
/// Makes an argument encoder.
- (nonnull id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex reflection:(MTLAutoreleasedArgument * _Nullable)reflection API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
/// The options.
@property (readonly) MTLFunctionOptions options API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@end

enum __attribute__((enum_extensibility(open))) MTLLanguageVersion : NSUInteger;
typedef enum MTLLanguageVersion MTLLanguageVersion;

/// The versions of the language.
enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLLanguageVersion : NSUInteger {
    /// Version 1.0.
    MTLLanguageVersion1_0 API_DEPRECATED("No longer supported.", ios(9.0, 16.0)) API_UNAVAILABLE(macos, macCatalyst) = (1 << 16),
    /// Version 1.1.
    MTLLanguageVersion1_1 API_AVAILABLE(macos(10.11), ios(9.0)) = (1 << 16) + 1,
    /// Version 1.2.
    MTLLanguageVersion1_2 API_AVAILABLE(macos(10.12), ios(10.0)) = (1 << 16) + 2,
    /// Version 2.0.
    MTLLanguageVersion2_0 API_AVAILABLE(macos(10.13), ios(11.0)) = (2 << 16),
    /// Version 2.1.
    MTLLanguageVersion2_1 API_AVAILABLE(macos(10.14), ios(12.0)) = (2 << 16) + 1,
    /// Version 2.2.
    MTLLanguageVersion2_2 API_AVAILABLE(macos(10.15), ios(13.0)) = (2 << 16) + 2,
    /// Version 2.3.
    MTLLanguageVersion2_3 API_AVAILABLE(macos(11.0), ios(14.0)) = (2 << 16) + 3,
    /// Version 2.4.
    MTLLanguageVersion2_4 API_AVAILABLE(macos(12.0), ios(15.0)) = (2 << 16) + 4,
    /// Version 3.0.
    MTLLanguageVersion3_0 API_AVAILABLE(macos(13.0), ios(16.0)) = (3 << 16) + 0,
    /// Version 3.1.
    MTLLanguageVersion3_1 API_AVAILABLE(macos(14.0), ios(17.0)) = (3 << 16) + 1,
    /// Version 3.2.
    MTLLanguageVersion3_2 API_AVAILABLE(macos(15.0), ios(18.0)) = (3 << 16) + 2,
    /// Version 4.0.
    MTLLanguageVersion4_0 API_AVAILABLE(macos(26.0), ios(26.0)) = (4 << 16) + 0,
    /// Version 4.1.
    MTLLanguageVersion4_1 API_AVAILABLE(macos(27.0), ios(27.0)) = (4 << 16) + 1
};
enum __attribute__((enum_extensibility(open))) MTLLibraryType : NSInteger;
typedef enum MTLLibraryType MTLLibraryType;

/// Whether a library can be used by others.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLLibraryType : NSInteger {
    /// Executable.
    MTLLibraryTypeExecutable = 0,
    /// Dynamic.
    MTLLibraryTypeDynamic = 1
};
enum __attribute__((enum_extensibility(open))) MTLLibraryOptimizationLevel : NSInteger;
typedef enum MTLLibraryOptimizationLevel MTLLibraryOptimizationLevel;

/// Whether code should be fast or small.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLLibraryOptimizationLevel : NSInteger {
    /// As usual.
    MTLLibraryOptimizationLevelDefault = 0,
    /// Size.
    MTLLibraryOptimizationLevelSize = 1
};
enum __attribute__((enum_extensibility(open))) MTLCompileSymbolVisibility : NSInteger;
typedef enum MTLCompileSymbolVisibility MTLCompileSymbolVisibility;

/// Whether others can use a function.
enum API_AVAILABLE(macos(13.3), ios(16.4)) MTLCompileSymbolVisibility : NSInteger {
    /// As usual.
    MTLCompileSymbolVisibilityDefault = 0,
    /// Hidden.
    MTLCompileSymbolVisibilityHidden = 1
};
enum __attribute__((enum_extensibility(open))) MTLMathMode : NSInteger;
typedef enum MTLMathMode MTLMathMode;

/// How exactly to compute.
enum MTLMathMode : NSInteger {
    /// Safe.
    MTLMathModeSafe = 0,
    /// Relaxed.
    MTLMathModeRelaxed = 1,
    /// Fast.
    MTLMathModeFast = 2
};
enum __attribute__((enum_extensibility(open))) MTLMathFloatingPointFunctions : NSInteger;
typedef enum MTLMathFloatingPointFunctions MTLMathFloatingPointFunctions;

/// How exact functions such as the sine are.
enum MTLMathFloatingPointFunctions : NSInteger {
    /// Fast.
    MTLMathFloatingPointFunctionsFast = 0,
    /// Precise.
    MTLMathFloatingPointFunctionsPrecise = 1
};
enum __attribute__((enum_extensibility(open))) MTLFloatingPointConversionRoundingMode : NSInteger;
typedef enum MTLFloatingPointConversionRoundingMode MTLFloatingPointConversionRoundingMode;

/// How numbers are rounded.
enum MTLFloatingPointConversionRoundingMode : NSInteger {
    /// To nearest even.
    MTLFloatingPointConversionRoundingModeToNearestEven = 0,
    /// Toward zero.
    MTLFloatingPointConversionRoundingModeTowardZero = 1
};

/// How to compile a source.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLCompileOptions : NSObject <NSCopying>
/// The preprocessor macros.
@property (readwrite, copy, nonatomic, nullable) NSDictionary<NSString *,NSObject *> *preprocessorMacros;
/// Whether this is on: fast math.
@property (readwrite, nonatomic) BOOL fastMathEnabled API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.11, 15.0));
/// The math mode.
@property (readwrite, nonatomic) MTLMathMode mathMode API_AVAILABLE(ios(18.0), macos(15.0));
/// The math floating point functions.
@property (nonatomic) MTLMathFloatingPointFunctions mathFloatingPointFunctions API_AVAILABLE(ios(18.0), macos(15.0));
/// The language version.
@property (readwrite, nonatomic) MTLLanguageVersion languageVersion API_AVAILABLE(ios(9.0), macos(10.11));
/// The library type.
@property (readwrite, nonatomic) MTLLibraryType libraryType API_AVAILABLE(ios(14.0), macos(11.0));
/// The install name.
@property (readwrite, copy, nonatomic, nullable) NSString *installName API_AVAILABLE(ios(14.0), macos(11.0));
/// The libraries.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLDynamicLibrary>> *libraries API_AVAILABLE(ios(14.0), macos(11.0));
/// Whether this is so: preserve invariance.
@property (readwrite, nonatomic) BOOL preserveInvariance API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0));
/// The optimization level.
@property (readwrite, nonatomic) MTLLibraryOptimizationLevel optimizationLevel API_AVAILABLE(ios(16.0), macos(13.0));
/// The compile symbol visibility.
@property (readwrite, nonatomic) MTLCompileSymbolVisibility compileSymbolVisibility API_AVAILABLE(ios(16.4), macos(13.3));
/// Whether this is so: allow referencing undefined symbols.
@property (readwrite, nonatomic) BOOL allowReferencingUndefinedSymbols API_AVAILABLE(ios(16.4), macos(13.3));
/// The most there can be: total threads per threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(16.4), macos(13.3));
/// How many it has to be: threads per threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether this is on: logging.
@property (readwrite, nonatomic) BOOL enableLogging API_AVAILABLE(ios(18.0), macos(15.0));
/// The floating point conversion rounding mode.
@property (readwrite, nonatomic) MTLFloatingPointConversionRoundingMode floatingPointConversionRoundingMode API_AVAILABLE(ios(27.0), macos(27.0));
@end

/// What is known of a function.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLFunctionReflection : NSObject
/// The bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *bindings;
/// The user annotation.
@property (readonly, nullable) NSString *userAnnotation API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// The domain of errors: library error.
API_AVAILABLE(macos(10.11), ios(8.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLLibraryErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLLibraryError : NSUInteger;
typedef enum MTLLibraryError MTLLibraryError;

/// What can go wrong with a library.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLLibraryError : NSUInteger {
    /// This device can't do it.
    MTLLibraryErrorUnsupported = 1,
    /// Something went wrong inside.
    MTLLibraryErrorInternal = 2,
    /// The source can't be compiled.
    MTLLibraryErrorCompileFailure = 3,
    /// The source was compiled with warnings.
    MTLLibraryErrorCompileWarning = 4,
    /// Function not found.
    MTLLibraryErrorFunctionNotFound API_AVAILABLE(macos(10.12), ios(10.0)) = 5,
    /// File not found.
    MTLLibraryErrorFileNotFound API_AVAILABLE(macos(10.12), ios(10.0)) = 6
};

/// Compiled functions.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLLibrary <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// Makes a function.
- (nullable id<MTLFunction>)newFunctionWithName:(nonnull NSString *)functionName;
/// Makes a function.
- (nullable id<MTLFunction>)newFunctionWithName:(nonnull NSString *)name constantValues:(nonnull MTLFunctionConstantValues *)constantValues error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes a function.
- (void)newFunctionWithName:(nonnull NSString *)name constantValues:(nonnull MTLFunctionConstantValues *)constantValues completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0));
/// What is known of a function.
- (nullable MTLFunctionReflection *)reflectionForFunctionWithName:(nonnull NSString *)functionName API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a function.
- (void)newFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0));
/// Makes a function.
- (nullable id<MTLFunction>)newFunctionWithDescriptor:(nonnull MTLFunctionDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0));
/// Makes an intersection function.
- (void)newIntersectionFunctionWithDescriptor:(nonnull MTLIntersectionFunctionDescriptor *)descriptor completionHandler:(nonnull void (^)(id<MTLFunction> _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes an intersection function.
- (nullable id<MTLFunction>)newIntersectionFunctionWithDescriptor:(nonnull MTLIntersectionFunctionDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// The function names.
@property (readonly) NSArray<NSString *> * _Nonnull functionNames;
/// The type.
@property (readonly) MTLLibraryType type API_AVAILABLE(ios(14.0), macos(11.0));
/// The install name.
@property (readonly, nullable) NSString *installName API_AVAILABLE(ios(14.0), macos(11.0));
@end

#ifdef __cplusplus
}
#endif
