#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLExport.h>
#import <CoreVideo/CVPixelBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MLMultiArrayDataType : NSInteger;
typedef enum MLMultiArrayDataType MLMultiArrayDataType;

enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) MLMultiArrayDataType : NSInteger {
    MLMultiArrayDataTypeDouble = 65536 | 64,
    MLMultiArrayDataTypeFloat64 API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 65536 | 64,
    MLMultiArrayDataTypeFloat32 = 65536 | 32,
    MLMultiArrayDataTypeFloat16 API_AVAILABLE(macos(12.0), ios(16.0), watchos(9.0), tvos(16.0)) = 65536 | 16,
    MLMultiArrayDataTypeFloat API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) = 65536 | 32,
    MLMultiArrayDataTypeInt32 = 131072 | 32,
    MLMultiArrayDataTypeInt8 API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) = 131072 | 8
};

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLMultiArray : NSObject <NSSecureCoding>
@property (readonly, nonatomic) void *dataPointer __attribute__((objc_returns_inner_pointer)) API_DEPRECATED("No longer supported.", ios(11.0, 100000.0), macos(10.13, 100000.0), tvos(11.0, 100000.0), watchos(4.0, 100000.0));
@property (readonly, nonatomic) MLMultiArrayDataType dataType;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull shape;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull strides;
@property (readonly, nonatomic) NSInteger count;
@property (readonly, nonatomic, nullable) CVPixelBufferRef pixelBuffer API_AVAILABLE(ios(16.0), macos(12.0), tvos(16.0), watchos(9.0));
@end

@interface MLMultiArray(Creation)
- (nullable instancetype)initWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)initWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType strides:(nonnull NSArray<NSNumber *> *)strides __attribute__((swift_private)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
- (nullable instancetype)initWithDataPointer:(nonnull void *)dataPointer shape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType strides:(nonnull NSArray<NSNumber *> *)strides deallocator:(void (^ _Nullable)(void * _Nonnull))deallocator error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)initWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer shape:(nonnull NSArray<NSNumber *> *)shape API_AVAILABLE(macos(12.0), ios(16.0), watchos(9.0), tvos(16.0));
@end

@interface MLMultiArray(ScopedBufferAccess)
- (void)getBytesWithHandler:(nonnull void (^)(const void * _Nonnull, NSInteger))handler API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.5), tvos(15.4)) __attribute__((swift_private));
- (void)getMutableBytesWithHandler:(nonnull void (^)(void * _Nonnull, NSInteger, NSArray<NSNumber *> * _Nonnull))handler API_AVAILABLE(macos(12.3), ios(15.4), watchos(8.5), tvos(15.4)) __attribute__((swift_private));
@end

@interface MLMultiArray(Concatenating)
+ (nonnull instancetype)multiArrayByConcatenatingMultiArrays:(nonnull NSArray<MLMultiArray *> *)multiArrays alongAxis:(NSInteger)axis dataType:(MLMultiArrayDataType)dataType API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

@interface MLMultiArray(NSNumberDataAccess)
- (nonnull NSNumber *)objectAtIndexedSubscript:(NSInteger)idx;
- (nonnull NSNumber *)objectForKeyedSubscript:(nonnull NSArray<NSNumber *> *)key;
- (void)setObject:(nonnull NSNumber *)obj atIndexedSubscript:(NSInteger)idx;
- (void)setObject:(nonnull NSNumber *)obj forKeyedSubscript:(nonnull NSArray<NSNumber *> *)key;
@end

@interface MLMultiArray(Transferring)
- (void)transferToMultiArray:(nonnull MLMultiArray *)destinationMultiArray API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
@end

#ifdef __cplusplus
}
#endif
