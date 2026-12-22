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

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CompilerDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (strong, nullable) id<MTL4PipelineDataSetSerializer> pipelineDataSetSerializer;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CompilerTaskOptions : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSArray<id<MTL4Archive>> *lookupArchives;
@end

typedef void (^MTL4NewBinaryFunctionCompletionHandler)(id<MTL4BinaryFunction> _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(26.0), ios(26.0));
typedef void (^MTL4NewMachineLearningPipelineStateCompletionHandler)(id<MTL4MachineLearningPipelineState> _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(26.0), ios(26.0));

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4Compiler <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
@property (readonly, strong, nullable) id<MTL4PipelineDataSetSerializer> pipelineDataSetSerializer;
- (nullable id<MTLLibrary>)newLibraryWithDescriptor:(nonnull MTL4LibraryDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLDynamicLibrary>)newDynamicLibrary:(nonnull id<MTLLibrary>)library error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLDynamicLibrary>)newDynamicLibraryWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4PipelineStageDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4RenderPipelineDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateBySpecializationWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor pipeline:(nonnull id<MTLRenderPipelineState>)pipeline error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTL4BinaryFunction>)newBinaryFunctionWithDescriptor:(nonnull MTL4BinaryFunctionDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions error:(NSError * _Nullable * _Nullable)error;
- (nonnull id<MTL4CompilerTask>)newLibraryWithDescriptor:(nonnull MTL4LibraryDescriptor *)descriptor completionHandler:(nonnull MTLNewLibraryCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newDynamicLibrary:(nonnull id<MTLLibrary>)library completionHandler:(nonnull MTLNewDynamicLibraryCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newDynamicLibraryWithURL:(nonnull NSURL *)url completionHandler:(nonnull MTLNewDynamicLibraryCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newComputePipelineStateWithDescriptor:(nonnull MTL4ComputePipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4PipelineStageDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewComputePipelineStateCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor dynamicLinkingDescriptor:(nullable MTL4RenderPipelineDynamicLinkingDescriptor *)dynamicLinkingDescriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler;
- (nonnull id<MTL4CompilerTask>)newRenderPipelineStateBySpecializationWithDescriptor:(nonnull MTL4PipelineDescriptor *)descriptor pipeline:(nonnull id<MTLRenderPipelineState>)pipeline completionHandler:(nonnull MTLNewRenderPipelineStateCompletionHandler)completionHandler API_AVAILABLE(macos(26.0), ios(26.0));
- (nonnull id<MTL4CompilerTask>)newBinaryFunctionWithDescriptor:(nonnull MTL4BinaryFunctionDescriptor *)descriptor compilerTaskOptions:(nullable MTL4CompilerTaskOptions *)compilerTaskOptions completionHandler:(nonnull MTL4NewBinaryFunctionCompletionHandler)completionHandler;
- (nullable id<MTL4MachineLearningPipelineState>)newMachineLearningPipelineStateWithDescriptor:(nonnull MTL4MachineLearningPipelineDescriptor *)descriptor error:(NSError * _Nullable * _Nullable)error;
- (nonnull id<MTL4CompilerTask>)newMachineLearningPipelineStateWithDescriptor:(nonnull MTL4MachineLearningPipelineDescriptor *)descriptor completionHandler:(nonnull MTL4NewMachineLearningPipelineStateCompletionHandler)completionHandler;
@end

#ifdef __cplusplus
}
#endif
