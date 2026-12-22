#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLModel.h>

@interface MLModel(MLModelCompilation)
+ (nullable NSURL *)compileModelAtURL:(nonnull NSURL *)modelURL error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.13, 100000), ios(11.0, 100000), tvos(11.0, 100000)) API_UNAVAILABLE(watchos);
+ (void)compileModelAtURL:(nonnull NSURL *)modelURL completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) __attribute__((swift_async_name("compileModel(at:)")));
@end
