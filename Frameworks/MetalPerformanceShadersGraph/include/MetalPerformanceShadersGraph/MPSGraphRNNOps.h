#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphRNNActivation : NSUInteger;
typedef enum MPSGraphRNNActivation MPSGraphRNNActivation;

enum MPSGraphRNNActivation : NSUInteger {
    MPSGraphRNNActivationNone API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("none"))) = 0L,
    MPSGraphRNNActivationRelu API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)),
    MPSGraphRNNActivationTanh API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)),
    MPSGraphRNNActivationSigmoid API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)),
    MPSGraphRNNActivationHardSigmoid API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4))
};

API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4))
@interface MPSGraphSingleGateRNNDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) BOOL reverse;
@property (readwrite, nonatomic) BOOL bidirectional;
@property (readwrite, nonatomic) BOOL training;
@property (readwrite, nonatomic) MPSGraphRNNActivation activation;
+ (nullable instancetype)descriptor;
@end

API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4))
@interface MPSGraphLSTMDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) BOOL reverse;
@property (readwrite, nonatomic) BOOL bidirectional;
@property (readwrite, nonatomic) BOOL produceCell;
@property (readwrite, nonatomic) BOOL training;
@property (readwrite, nonatomic) BOOL forgetGateLast;
@property (readwrite, nonatomic) MPSGraphRNNActivation inputGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation forgetGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation cellGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation outputGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation activation;
+ (nullable instancetype)descriptor;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0))
@interface MPSGraphGRUDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) BOOL reverse;
@property (readwrite, nonatomic) BOOL bidirectional;
@property (readwrite, nonatomic) BOOL training;
@property (readwrite, nonatomic) BOOL resetGateFirst;
@property (readwrite, nonatomic) BOOL resetAfter;
@property (readwrite, nonatomic) BOOL flipZ;
@property (readwrite, nonatomic) MPSGraphRNNActivation updateGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation resetGateActivation;
@property (readwrite, nonatomic) MPSGraphRNNActivation outputGateActivation;
+ (nullable instancetype)descriptor;
@end

API_AVAILABLE(ios(15.4), macos(12.3), tvos(15.4))
@interface MPSGraph(MPSGraphRNNOps)
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNN(_:recurrentWeight:inputWeight:bias:initState:mask:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNN(_:recurrentWeight:inputWeight:bias:initState:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNN(_:recurrentWeight:initState:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState stateGradient:(MPSGraphTensor * _Nullable)stateGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNNGradients(_:recurrentWeight:sourceGradient:zState:stateGradient:inputWeight:bias:initState:mask:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNNGradients(_:recurrentWeight:sourceGradient:zState:inputWeight:bias:initState:mask:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNNGradients(_:recurrentWeight:sourceGradient:zState:inputWeight:bias:initState:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)singleGateRNNGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphSingleGateRNNDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("singleGateRNNGradients(_:recurrentWeight:sourceGradient:zState:initState:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask peephole:(MPSGraphTensor * _Nullable)peephole descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTM(_:recurrentWeight:inputWeight:bias:initState:initCell:mask:peephole:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTM(_:recurrentWeight:inputWeight:bias:initState:initCell:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTM(_:recurrentWeight:initState:initCell:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd stateGradient:(MPSGraphTensor * _Nullable)stateGradient cellGradient:(MPSGraphTensor * _Nullable)cellGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask peephole:(MPSGraphTensor * _Nullable)peephole descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTMGradients(_:recurrentWeight:sourceGradient:zState:cellOutputFwd:stateGradient:cellGradient:inputWeight:bias:initState:initCell:mask:peephole:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell mask:(MPSGraphTensor * _Nullable)mask descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTMGradients(_:recurrentWeight:sourceGradient:zState:cellOutputFwd:inputWeight:bias:initState:initCell:mask:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState initCell:(MPSGraphTensor * _Nullable)initCell descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTMGradients(_:recurrentWeight:sourceGradient:zState:cellOutputFwd:inputWeight:bias:initState:initCell:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)LSTMGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState cellOutputFwd:(nonnull MPSGraphTensor *)cellOutputFwd descriptor:(nonnull MPSGraphLSTMDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("LSTMGradients(_:recurrentWeight:sourceGradient:zState:cellOutputFwd:descriptor:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask secondaryBias:(MPSGraphTensor * _Nullable)secondaryBias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRU(_:recurrentWeight:inputWeight:bias:initState:mask:secondaryBias:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRU(_:recurrentWeight:inputWeight:bias:initState:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull NSArray<MPSGraphTensor *> *)GRUWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRU(_:recurrentWeight:inputWeight:bias:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd stateGradient:(MPSGraphTensor * _Nullable)stateGradient inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState mask:(MPSGraphTensor * _Nullable)mask secondaryBias:(MPSGraphTensor * _Nullable)secondaryBias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRUGradients(_:recurrentWeight:sourceGradient:zState:outputFwd:stateGradient:inputWeight:bias:initState:mask:secondaryBias:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias initState:(MPSGraphTensor * _Nullable)initState descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRUGradients(_:recurrentWeight:sourceGradient:zState:outputFwd:inputWeight:bias:initState:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull NSArray<MPSGraphTensor *> *)GRUGradientsWithSourceTensor:(nonnull MPSGraphTensor *)source recurrentWeight:(nonnull MPSGraphTensor *)recurrentWeight sourceGradient:(nonnull MPSGraphTensor *)sourceGradient zState:(nonnull MPSGraphTensor *)zState outputFwd:(nonnull MPSGraphTensor *)outputFwd inputWeight:(MPSGraphTensor * _Nullable)inputWeight bias:(MPSGraphTensor * _Nullable)bias descriptor:(nonnull MPSGraphGRUDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("GRUGradients(_:recurrentWeight:sourceGradient:zState:outputFwd:inputWeight:bias:descriptor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
@end

#ifdef __cplusplus
}
#endif
