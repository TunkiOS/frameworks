#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSNeuralNetworkTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSCNNNeuronType : int32_t;
typedef enum MPSCNNNeuronType MPSCNNNeuronType;

enum MPSCNNNeuronType : int32_t {
    MPSCNNNeuronTypeNone API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("none"))) = 0,
    MPSCNNNeuronTypeReLU API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeLinear API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeSigmoid API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeHardSigmoid API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeTanH API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeAbsolute API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeSoftPlus API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeSoftSign API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeELU API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypePReLU API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypeReLUN API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)),
    MPSCNNNeuronTypePower API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNNeuronTypeExponential API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNNeuronTypeLogarithm API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)),
    MPSCNNNeuronTypeGeLU API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)),
    MPSCNNNeuronTypeCount API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
};

#ifdef __cplusplus
}
#endif
