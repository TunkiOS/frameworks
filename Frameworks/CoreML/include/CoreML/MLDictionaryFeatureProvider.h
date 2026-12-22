#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureProvider.h>
#import <CoreML/MLFeatureValue.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLDictionaryFeatureProvider : NSObject <MLFeatureProvider, NSFastEnumeration, NSSecureCoding>
@property (readonly, nonatomic) NSDictionary<NSString *,MLFeatureValue *> * _Nonnull dictionary;
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary error:(NSError * _Nullable * _Nullable)error;
- (nullable MLFeatureValue *)objectForKeyedSubscript:(nonnull NSString *)featureName;
@end

#ifdef __cplusplus
}
#endif
