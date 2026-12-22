#pragma once
#include <os/availability.h>
#import <stdint.h>

typedef struct {
    uint32_t sourceRowOffset;
    uint32_t sourceColumnOffset;
    uint32_t destinationRowOffset;
    uint32_t destinationColumnOffset;
} MPSMatrixCopyOffsets;

#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixCopyDescriptor : NSObject
+ (nonnull instancetype)descriptorWithSourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix offsets:(MPSMatrixCopyOffsets)offsets API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device count:(NSUInteger)count __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)setCopyOperationAtIndex:(NSUInteger)index sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix offsets:(MPSMatrixCopyOffsets)offsets API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithSourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices offsetVector:(MPSVector * _Nullable)offsets offset:(NSUInteger)byteOffset __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixCopy : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device copyRows:(NSUInteger)copyRows copyColumns:(NSUInteger)copyColumns sourcesAreTransposed:(BOOL)sourcesAreTransposed destinationsAreTransposed:(BOOL)destinationsAreTransposed __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@property (readonly, nonatomic) NSUInteger copyRows;
@property (readonly, nonatomic) NSUInteger copyColumns;
@property (readonly, nonatomic) BOOL sourcesAreTransposed;
@property (readonly, nonatomic) BOOL destinationsAreTransposed;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer copyDescriptor:(MPSMatrixCopyDescriptor * _Nonnull)copyDescriptor __attribute__((swift_name("encode(commandBuffer:copyDescriptor:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer copyDescriptor:(MPSMatrixCopyDescriptor * _Nonnull)copyDescriptor rowPermuteIndices:(MPSVector * _Nullable)rowPermuteIndices rowPermuteOffset:(NSUInteger)rowPermuteOffset columnPermuteIndices:(MPSVector * _Nullable)columnPermuteIndices columnPermuteOffset:(NSUInteger)columnPermuteOffset __attribute__((swift_name("encode(commandBuffer:copyDescriptor:rowPermuteIndices:rowPermuteOffset:columnPermuteIndices:columnPermuteOffset:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

#ifdef __cplusplus
}
#endif
