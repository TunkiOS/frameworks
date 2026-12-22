#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

@class MLUpdateContext;
@class MLUpdateProgressHandlers;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLUpdateTask : MLTask
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData configuration:(nullable MLModelConfiguration *)configuration completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData completionHandler:(nonnull void (^)(MLUpdateContext * _Nonnull))completionHandler error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData configuration:(nullable MLModelConfiguration *)configuration progressHandlers:(nonnull MLUpdateProgressHandlers *)progressHandlers error:(NSError * _Nullable * _Nullable)error;
+ (nullable instancetype)updateTaskForModelAtURL:(nonnull NSURL *)modelURL trainingData:(nonnull id<MLBatchProvider>)trainingData progressHandlers:(nonnull MLUpdateProgressHandlers *)progressHandlers error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
- (void)resumeWithParameters:(nonnull NSDictionary<MLParameterKey *,id> *)updateParameters;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull id)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
