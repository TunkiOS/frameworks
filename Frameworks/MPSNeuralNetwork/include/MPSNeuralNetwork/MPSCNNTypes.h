#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) MPSCNNLossType : uint32_t;
typedef enum MPSCNNLossType MPSCNNLossType;

enum MPSCNNLossType : uint32_t {
    MPSCNNLossTypeMeanAbsoluteError API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("meanAbsoluteError"))) = 0,
    MPSCNNLossTypeMeanSquaredError API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeSoftMaxCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeSigmoidCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCategoricalCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeHinge API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeHuber API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCosineDistance API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeLog API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeKullbackLeiblerDivergence API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCount
};
#else

enum {
    MPSCNNLossTypeMeanAbsoluteError API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 0,
    MPSCNNLossTypeMeanSquaredError API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeSoftMaxCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeSigmoidCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCategoricalCrossEntropy API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeHinge API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeHuber API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCosineDistance API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeLog API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeKullbackLeiblerDivergence API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNLossTypeCount
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MPSCNNReductionType : int32_t;
typedef enum MPSCNNReductionType MPSCNNReductionType;

enum MPSCNNReductionType : int32_t {
    MPSCNNReductionTypeNone API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("none"))) = 0,
    MPSCNNReductionTypeSum API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeMean API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeSumByNonZeroWeights API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeCount
};
#else
typedef int32_t MPSCNNReductionType;

enum {
    MPSCNNReductionTypeNone API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 0,
    MPSCNNReductionTypeSum API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeMean API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeSumByNonZeroWeights API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNReductionTypeCount
};
#endif

#ifdef __cplusplus
}
#endif
