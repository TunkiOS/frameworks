#pragma once
#include <os/availability.h>
#import <CoreML/MLBatchProvider.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLArrayBatchProvider : NSObject <MLBatchProvider>
@property (readonly, nonatomic) NSArray<id<MLFeatureProvider>> * _Nonnull array;
- (nonnull instancetype)initWithFeatureProviderArray:(nonnull NSArray<id<MLFeatureProvider>> *)array;
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,NSArray *> *)dictionary error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
