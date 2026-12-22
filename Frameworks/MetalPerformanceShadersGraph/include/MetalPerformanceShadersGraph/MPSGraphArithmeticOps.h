#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphArithmeticOps)
- (nonnull MPSGraphTensor *)identityWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)exponentWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)exponentBase2WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)exponentBase10WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)logarithmWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)logarithmBase2WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)logarithmBase10WithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)squareWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)squareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)reciprocalSquareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("reciprocalSquareRoot(_:name:)"))) API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0));
- (nonnull MPSGraphTensor *)reverseSquareRootWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_DEPRECATED("No longer supported.", macos(11.0, 15.0), ios(14.0, 18.0), tvos(14.0, 18.0));
- (nonnull MPSGraphTensor *)reciprocalWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)absoluteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)absoluteSquareWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("absoluteSquare(tensor:name:)")));
- (nonnull MPSGraphTensor *)negativeWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)signWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)signbitWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)ceilWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)floorWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)roundWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)rintWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)sinWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)cosWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)tanWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)sinhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)coshWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)tanhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)asinWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)acosWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)atanWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)asinhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)acoshWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)atanhWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)notWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)isInfiniteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)isFiniteWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)isNaNWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)erfWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)truncateWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("truncate(_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)bitwiseNOTWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseNOT(_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)bitwisePopulationCountWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwisePopulationCount(_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)conjugateWithTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("conjugate(tensor:name:)")));
- (nonnull MPSGraphTensor *)additionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("addition(_:_:name:)")));
- (nonnull MPSGraphTensor *)subtractionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("subtraction(_:_:name:)")));
- (nonnull MPSGraphTensor *)multiplicationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("multiplication(_:_:name:)")));
- (nonnull MPSGraphTensor *)divisionWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("division(_:_:name:)")));
- (nonnull MPSGraphTensor *)moduloWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("modulo(_:_:name:)")));
- (nonnull MPSGraphTensor *)powerWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("power(_:_:name:)")));
- (nonnull MPSGraphTensor *)minimumWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("minimum(_:_:name:)")));
- (nonnull MPSGraphTensor *)maximumWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("maximum(_:_:name:)")));
- (nonnull MPSGraphTensor *)minimumWithNaNPropagationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("minimumWithNaNPropagation(_:_:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)maximumWithNaNPropagationWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("maximumWithNaNPropagation(_:_:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)equalWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("equal(_:_:name:)")));
- (nonnull MPSGraphTensor *)notEqualWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("notEqual(_:_:name:)")));
- (nonnull MPSGraphTensor *)lessThanWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("lessThan(_:_:name:)")));
- (nonnull MPSGraphTensor *)lessThanOrEqualToWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("lessThanOrEqualTo(_:_:name:)")));
- (nonnull MPSGraphTensor *)greaterThanWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("greaterThan(_:_:name:)")));
- (nonnull MPSGraphTensor *)greaterThanOrEqualToWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("greaterThanOrEqualTo(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalAND(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalOR(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalNANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalNAND(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalNORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalNOR(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalXORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalXOR(_:_:name:)")));
- (nonnull MPSGraphTensor *)logicalXNORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("logicalXNOR(_:_:name:)")));
- (nonnull MPSGraphTensor *)atan2WithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)bitwiseANDWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseAND(_:_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)bitwiseORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseOR(_:_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)bitwiseXORWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseXOR(_:_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)bitwiseLeftShiftWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseLeftShift(_:_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)bitwiseRightShiftWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("bitwiseRightShift(_:_:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)selectWithPredicateTensor:(nonnull MPSGraphTensor *)predicateTensor truePredicateTensor:(nonnull MPSGraphTensor *)truePredicateTensor falsePredicateTensor:(nonnull MPSGraphTensor *)falseSelectTensor name:(NSString * _Nullable)name __attribute__((swift_name("select(predicate:trueTensor:falseTensor:name:)")));
- (nonnull MPSGraphTensor *)clampWithTensor:(nonnull MPSGraphTensor *)tensor minValueTensor:(nonnull MPSGraphTensor *)minValueTensor maxValueTensor:(nonnull MPSGraphTensor *)maxValueTensor name:(NSString * _Nullable)name __attribute__((swift_name("clamp(_:min:max:name:)")));
- (nonnull MPSGraphTensor *)divisionNoNaNWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("divisionNoNaN(_:_:name:)")));
- (nonnull MPSGraphTensor *)floorModuloWithPrimaryTensor:(nonnull MPSGraphTensor *)primaryTensor secondaryTensor:(nonnull MPSGraphTensor *)secondaryTensor name:(NSString * _Nullable)name __attribute__((swift_name("floorModulo(_:_:name:)")));
- (nonnull MPSGraphTensor *)realPartOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("realPartOfTensor(tensor:name:)")));
- (nonnull MPSGraphTensor *)imaginaryPartOfTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("imaginaryPartOfTensor(tensor:name:)")));
- (nonnull MPSGraphTensor *)complexTensorWithRealTensor:(nonnull MPSGraphTensor *)realTensor imaginaryTensor:(nonnull MPSGraphTensor *)imaginaryTensor name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("complexTensor(realTensor:imaginaryTensor:name:)")));
- (nonnull MPSGraphTensor *)planarTensorWithComplexTensor:(nonnull MPSGraphTensor *)tensor name:(NSString * _Nullable)name API_AVAILABLE(macos(26.3), ios(26.3), tvos(26.3)) __attribute__((swift_name("planarTensor(tensor:name:)")));
@end

#ifdef __cplusplus
}
#endif
