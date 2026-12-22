#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNNeuronDescriptor : NSObject <NSCopying, NSSecureCoding>
@property (readwrite, nonatomic) MPSCNNNeuronType neuronType;
@property (readwrite, nonatomic) float a;
@property (readwrite, nonatomic) float b;
@property (readwrite, nonatomic) float c;
@property (readwrite, retain, nonatomic, nullable) NSData *data;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType;
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a;
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a b:(float)b;
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronDescriptorWithType:(MPSCNNNeuronType)neuronType a:(float)a b:(float)b c:(float)c;
+ (nonnull MPSNNNeuronDescriptor *)cnnNeuronPReLUDescriptorWithData:(NSData * _Nonnull)data noCopy:(bool)noCopy;
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuron : MPSCNNKernel
@property (readonly, nonatomic) MPSCNNNeuronType neuronType API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readonly, nonatomic) float a;
@property (readonly, nonatomic) float b;
@property (readonly, nonatomic) float c;
@property (readonly, retain, nonatomic, nullable) NSData *data API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device neuronDescriptor:(MPSNNNeuronDescriptor * _Nonnull)neuronDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronGradient : MPSCNNGradientKernel
@property (readonly, nonatomic) MPSCNNNeuronType neuronType;
@property (readonly, nonatomic) float a;
@property (readonly, nonatomic) float b;
@property (readonly, nonatomic) float c;
@property (readonly, retain, nonatomic, nullable) NSData *data;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device neuronDescriptor:(MPSNNNeuronDescriptor * _Nonnull)neuronDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuronLinear : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuronReLU : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronPReLU : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(const float * _Nonnull)a count:(NSUInteger)count __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuronSigmoid : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronHardSigmoid : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuronTanH : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNNeuronAbsolute : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronSoftPlus : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronSoftSign : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronELU : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronReLUN : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronPower : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronExponential : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronLogarithm : MPSCNNNeuron
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device a:(float)a b:(float)b c:(float)c __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13, 10.14), ios(10.0, 12.0), tvos(10.0, 12.0)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
