#pragma once
#include <os/availability.h>
#import <CoreML/MLFeatureType.h>
#import <CoreML/MLMultiArray.h>
#import <CoreML/MLSequence.h>
#import <CoreML/MLState.h>
#import <CoreML/MLExport.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLFeatureValue : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) MLFeatureType type;
@property (readonly, getter=isUndefined, nonatomic) BOOL undefined;
@property (readonly, nonatomic) int64_t int64Value;
@property (readonly, nonatomic) double doubleValue;
@property (readonly, copy, nonatomic) NSString * _Nonnull stringValue;
@property (readonly, nonatomic, nullable) MLMultiArray *multiArrayValue;
@property (readonly, nonatomic) NSDictionary<id,NSNumber *> * _Nonnull dictionaryValue;
@property (readonly, nonatomic, nullable) CVPixelBufferRef imageBufferValue;
@property (readonly, nonatomic, nullable) MLSequence *sequenceValue API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
+ (nonnull instancetype)featureValueWithInt64:(int64_t)value;
+ (nonnull instancetype)featureValueWithDouble:(double)value;
+ (nonnull instancetype)featureValueWithString:(nonnull NSString *)value;
+ (nonnull instancetype)featureValueWithMultiArray:(nonnull MLMultiArray *)value;
+ (nonnull instancetype)featureValueWithPixelBuffer:(nonnull CVPixelBufferRef)value;
+ (nonnull instancetype)featureValueWithSequence:(nonnull MLSequence *)sequence API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
+ (nonnull instancetype)undefinedFeatureValueWithType:(MLFeatureType)type;
+ (nullable instancetype)featureValueWithDictionary:(nonnull NSDictionary<id,NSNumber *> *)value error:(NSError * _Nullable * _Nullable)error;
- (BOOL)isEqualToFeatureValue:(nonnull MLFeatureValue *)value;
@end

#ifdef __cplusplus
}
#endif
