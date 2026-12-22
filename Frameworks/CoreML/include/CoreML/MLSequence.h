#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureType.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((visibility("default")))
@interface MLSequence : NSObject <NSSecureCoding>
@property (readonly, nonatomic) MLFeatureType type;
+ (nonnull instancetype)emptySequenceWithType:(MLFeatureType)type;
+ (nonnull instancetype)sequenceWithStringArray:(nonnull NSArray<NSString *> *)stringValues;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull stringValues;
+ (nonnull instancetype)sequenceWithInt64Array:(nonnull NSArray<NSNumber *> *)int64Values;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull int64Values;
@end

#ifdef __cplusplus
}
#endif
