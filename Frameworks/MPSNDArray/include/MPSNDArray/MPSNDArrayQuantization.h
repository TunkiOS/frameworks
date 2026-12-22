#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSKernel.h>
#import <MPSCore/MPSNDArray.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSNDArrayQuantizationScheme : NSUInteger;
typedef enum MPSNDArrayQuantizationScheme MPSNDArrayQuantizationScheme;

enum MPSNDArrayQuantizationScheme : NSUInteger {
    MPSNDArrayQuantizationTypeNone API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0)) __attribute__((swift_name("none"))) = 0,
    MPSNDArrayQuantizationTypeAffine API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0)),
    MPSNDArrayQuantizationTypeLUT API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
};

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayQuantizationDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MPSDataType quantizationDataType;
@property (readonly, nonatomic) MPSNDArrayQuantizationScheme quantizationScheme;
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayAffineQuantizationDescriptor : MPSNDArrayQuantizationDescriptor
@property (readwrite, nonatomic) BOOL hasZeroPoint;
@property (readwrite, nonatomic) BOOL hasMinValue;
@property (readwrite, nonatomic) bool implicitZeroPoint;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType hasZeroPoint:(BOOL)hasZeroPoint hasMinValue:(BOOL)hasMinValue;
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayLUTQuantizationDescriptor : MPSNDArrayQuantizationDescriptor
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType;
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType vectorAxis:(NSUInteger)vectorAxis;
@end

#ifdef __cplusplus
}
#endif
