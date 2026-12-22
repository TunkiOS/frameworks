#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphSparseStorageType : uint64_t;
typedef enum MPSGraphSparseStorageType MPSGraphSparseStorageType;

enum MPSGraphSparseStorageType : uint64_t {
    MPSGraphSparseStorageCOO API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("COO"))) = 0,
    MPSGraphSparseStorageCSC API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 1L,
    MPSGraphSparseStorageCSR API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 2L
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphCreateSparseOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) MPSGraphSparseStorageType sparseStorageType;
@property (readwrite, nonatomic) MPSDataType dataType;
+ (nullable instancetype)descriptorWithStorageType:(MPSGraphSparseStorageType)sparseStorageType dataType:(MPSDataType)dataType __attribute__((swift_name("sparseDescriptor(descriptorWithStorageType:dataType:)")));
@end

@interface MPSGraph(MPSGraphSparseOps)
- (nonnull MPSGraphTensor *)sparseTensorWithType:(MPSGraphSparseStorageType)sparseStorageType tensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensorArray shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("sparseTensor(sparseTensorWithType:tensors:shape:dataType:name:)")));
- (nonnull MPSGraphTensor *)sparseTensorWithDescriptor:(nonnull MPSGraphCreateSparseOpDescriptor *)sparseDescriptor tensors:(nonnull NSArray<MPSGraphTensor *> *)inputTensorArray shape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("sparseTensor(sparseTensorWithDescriptor:tensors:shape:name:)")));
@end

#ifdef __cplusplus
}
#endif
