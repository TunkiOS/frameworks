#pragma once
#include <os/availability.h>
#import <CoreML/MLModelDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0))
@interface MLModelAsset : NSObject
+ (nullable instancetype)modelAssetWithSpecificationData:(nonnull NSData *)specificationData error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("init(specification:)")));
+ (nullable instancetype)modelAssetWithSpecificationData:(nonnull NSData *)specificationData blobMapping:(nonnull NSDictionary<NSURL *,NSData *> *)blobMapping error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("init(specification:blobMapping:)")));
+ (nullable instancetype)modelAssetWithURL:(nonnull NSURL *)compiledModelURL error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (void)modelDescriptionWithCompletionHandler:(nonnull void (^)(MLModelDescription * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_async_name("getter:modelDescription()")));
- (void)modelDescriptionOfFunctionNamed:(nonnull NSString *)functionName completionHandler:(nonnull void (^)(MLModelDescription * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_async_name("modelDescription(of:)")));
- (void)functionNamesWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_async_name("getter:functionNames()")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
