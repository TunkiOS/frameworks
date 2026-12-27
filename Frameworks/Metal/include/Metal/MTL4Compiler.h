#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4CompilerTask.h>
#import <Metal/MTLLibrary.h>

@protocol MTLDevice;
@protocol MTLDynamicLibrary;
@class MTL4LibraryDescriptor;
@class MTL4FunctionDescriptor;
@class MTL4RenderPipelineDescriptor;
@class MTL4ComputePipelineDescriptor;
@class MTL4PipelineDescriptor;
@protocol MTL4BinaryFunction;
@protocol MTLComputePipelineState;
@protocol MTLRenderPipelineState;
@class MTL4MachineLearningPipelineDescriptor;
@protocol MTL4MachineLearningPipelineState;
@protocol MTL4Archive;
@protocol MTL4PipelineDataSetSerializer;
@class MTL4BinaryFunctionDescriptor;
@class MTL4PipelineStageDynamicLinkingDescriptor;
@class MTL4RenderPipelineDynamicLinkingDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a compiler.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CompilerDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The pipeline data set serializer.
@property (strong, nullable) id<MTL4PipelineDataSetSerializer> pipelineDataSetSerializer;
@end

/// For the newer commands: how to make a compiler task.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CompilerTaskOptions : NSObject <NSCopying>
/// The lookup archives.
@property (copy, nonatomic, nullable) NSArray<id<MTL4Archive>> *lookupArchives;
@end

/// Takes a new binary function, or an error.
typedef void (NS_SWIFT_SENDABLE ^MTL4NewBinaryFunctionCompletionHandler)(id<MTL4BinaryFunction> _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(26.0), ios(26.0));
/// Takes a new machine learning pipeline state, or an error.
typedef void (NS_SWIFT_SENDABLE ^MTL4NewMachineLearningPipelineStateCompletionHandler)(id<MTL4MachineLearningPipelineState> _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: compiler.
API_AVAILABLE(ios(26.0), macos(26.0))
NS_SWIFT_SENDABLE
@protocol MTL4Compiler <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The pipeline data set serializer.
@property (readonly, strong, nullable) id<MTL4PipelineDataSetSerializer> pipelineDataSetSerializer;
/// Makes a library.
- (nullable id<MTLLibrary>)newLibraryWithDescriptor:(nonnull MTL4LibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a dynamic library.
- (nullable id<MTLDynamicLibrary>)newDynamicLibrary:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error;
/// Makes a dynamic library.
- (nullable id<MTLDynamicLibrary>)newDynamicLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
/// Makes a compute pipeline state.
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4PipelineStageDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4RenderPipelineDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
/// Makes a render pipeline state by specialization.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateBySpecializationWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor pipeline:(nonnull id<MTLRenderPipelineState>)pipeline error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a binary function.
- (nullable id<MTL4BinaryFunction>)newBinaryFunctionWithDescriptor:(nonnull MTL4BinaryFunctionDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
/// Makes a library.
- (nonnull id<MTL4CompilerTask>)newLibraryWithDescriptor:(nonnull MTL4LibraryDescriptor *)descriptor completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler;
/// Makes a dynamic library.
- (nonnull id<MTL4CompilerTask>)newDynamicLibrary:(nonnull id<MTLLibrary>)library completionHandler:(nonnull MTLNewDynamicLibraryCompletionHandler)completionHandler;
/// Makes a dynamic library.
- (nonnull id<MTL4CompilerTask>)newDynamicLibraryWithURL:(nonnull NSURL *)url completionHandler:(nonnull MTLNewDynamicLibraryCompletionHandler)completionHandler;
/// Makes a compute pipeline state.
- (nonnull id<MTL4CompilerTask>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
/// Makes a compute pipeline state.
- (nonnull id<MTL4CompilerTask>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4PipelineStageDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
/// Makes a render pipeline state.
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
/// Makes a render pipeline state.
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4RenderPipelineDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
/// Makes a render pipeline state by specialization.
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateBySpecializationWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor pipeline:(nonnull id<MTLRenderPipelineState>)pipeline completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a binary function.
- (nonnull id<MTL4CompilerTask>)newBinaryFunctionWithDescriptor:(nonnull MTL4BinaryFunctionDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTL4NewBinaryFunctionCompletionHandler)completionHandler;
/// Makes a machine learning pipeline state.
- (nullable id<MTL4MachineLearningPipelineState>)newMachineLearningPipelineStateWithDescriptor:(nonnull MTL4MachineLearningPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
/// Makes a machine learning pipeline state.
- (nonnull id<MTL4CompilerTask>)newMachineLearningPipelineStateWithDescriptor:(nonnull MTL4MachineLearningPipelineDescriptor *)descriptor completionHandler:(nonnull MTL4NewMachineLearningPipelineStateCompletionHandler)completionHandler;
@end

#ifdef __cplusplus
}
#endif
