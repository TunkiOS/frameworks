#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphVariableOp : MPSGraphOperation
@property (readonly, nonatomic, nonnull) MPSShape *shape;
@property (readonly, nonatomic) MPSDataType dataType;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MemoryOps)
- (nonnull MPSGraphTensor *)placeholderWithShape:(MPSShape * _Nullable)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name __attribute__((swift_name("placeholder(shape:dataType:name:)")));
- (nonnull MPSGraphTensor *)placeholderWithShape:(MPSShape * _Nullable)shape name:(NSString * _Nullable)name __attribute__((swift_name("placeholder(shape:name:)")));
- (nonnull MPSGraphTensor *)constantWithData:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType __attribute__((swift_name("constant(_:shape:dataType:)")));
- (nonnull MPSGraphTensor *)constantWithScalar:(double)scalar dataType:(MPSDataType)dataType __attribute__((swift_name("constant(_:dataType:)")));
- (nonnull MPSGraphTensor *)constantWithScalar:(double)scalar shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType __attribute__((swift_name("constant(_:shape:dataType:)")));
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("complexConstant(realPart:imaginaryPart:)")));
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart dataType:(MPSDataType)dataType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("complexConstant(realPart:imaginaryPart:dataType:)")));
- (nonnull MPSGraphTensor *)constantWithRealPart:(double)realPart imaginaryPart:(double)imaginaryPart shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("complexConstant(realPart:imaginaryPart:shape:dataType:)")));
- (nonnull MPSGraphTensor *)variableWithData:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)variableFromTensorWithTensor:(MPSGraphTensor * _Nonnull)tensor name:(NSString * _Nullable)name __attribute__((swift_name("variableFromTensor(_:name:)"))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0));
- (nonnull MPSGraphTensor *)readVariable:(nonnull MPSGraphTensor *)variable name:(NSString * _Nullable)name __attribute__((swift_name("read(_:name:)")));
- (nonnull MPSGraphOperation *)assignVariable:(nonnull MPSGraphTensor *)variable withValueOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("assign(_:tensor:name:)")));
@end

#ifdef __cplusplus
}
#endif
