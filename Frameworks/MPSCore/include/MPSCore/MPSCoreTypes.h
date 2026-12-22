#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>
#import <Metal/Metal.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSKernelOptions : NSUInteger;
typedef enum MPSKernelOptions MPSKernelOptions;

enum MPSKernelOptions : NSUInteger {
    MPSKernelOptionsNone API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0)) __attribute__((swift_name("none"))) = 0U,
    MPSKernelOptionsSkipAPIValidation API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0)) = 1U << 0,
    MPSKernelOptionsAllowReducedPrecision API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0)) = 1U << 1,
    MPSKernelOptionsDisableInternalTiling API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 1U << 2,
    MPSKernelOptionsInsertDebugGroups API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 1U << 3,
    MPSKernelOptionsVerbose API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1U << 4
};
enum __attribute__((enum_extensibility(open))) MPSImageEdgeMode : NSUInteger;
typedef enum MPSImageEdgeMode MPSImageEdgeMode;

enum MPSImageEdgeMode : NSUInteger {
    MPSImageEdgeModeZero API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0)) __attribute__((swift_name("zero"))) = 0,
    MPSImageEdgeModeClamp API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0)) = 1,
    MPSImageEdgeModeMirror API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)),
    MPSImageEdgeModeMirrorWithEdge API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1)),
    MPSImageEdgeModeConstant API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
};
enum __attribute__((enum_extensibility(open))) MPSImageFeatureChannelFormat : NSUInteger;
typedef enum MPSImageFeatureChannelFormat MPSImageFeatureChannelFormat;

enum MPSImageFeatureChannelFormat : NSUInteger {
    MPSImageFeatureChannelFormatNone API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) __attribute__((swift_name("none"))) = 0,
    MPSImageFeatureChannelFormatUnorm8 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 1,
    MPSImageFeatureChannelFormatUnorm16 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 2,
    MPSImageFeatureChannelFormatFloat16 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 3,
    MPSImageFeatureChannelFormatFloat32 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 4,
    MPSImageFeatureChannelFormat_reserved0 API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 5,
    MPSImageFeatureChannelFormatCount API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
};
enum __attribute__((enum_extensibility(open))) MPSFloatDataTypeBit : uint32_t;
typedef enum MPSFloatDataTypeBit MPSFloatDataTypeBit;

enum MPSFloatDataTypeBit : uint32_t {
    MPSFloatDataTypeSignBit = 8388608,
    MPSFloatDataTypeExponentBit = 8126464,
    MPSFloatDataTypeMantissaBit = 261120
};
enum __attribute__((enum_extensibility(open))) MPSFloatDataTypeShift : uint32_t;
typedef enum MPSFloatDataTypeShift MPSFloatDataTypeShift;

enum MPSFloatDataTypeShift : uint32_t {
    MPSFloatDataTypeSignShift = 23,
    MPSFloatDataTypeExponentShift = 18,
    MPSFloatDataTypeMantissaShift = 10
};
enum __attribute__((enum_extensibility(open))) MPSDataType : uint32_t;
typedef enum MPSDataType MPSDataType;

enum MPSDataType : uint32_t {
    MPSDataTypeInvalid API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) __attribute__((swift_name("invalid"))) = 0,
    MPSDataTypeFloatBit API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 268435456,
    MPSDataTypeFloat32 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MPSDataTypeFloatBit | 32,
    MPSDataTypeFloat16 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MPSDataTypeFloatBit | 16,
    MPSDataTypeFloat4e2m1 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = MPSDataTypeFloatBit | 2162688 | 4,
    MPSDataTypeFloat8e4m3 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = MPSDataTypeFloatBit | 4390912 | 8,
    MPSDataTypeFloat8e5m2 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = MPSDataTypeFloatBit | 5373952 | 8,
    MPSDataTypeFloat8e8m0 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = MPSDataTypeFloatBit | 8388608 | 8,
    MPSDataTypeComplexBit API_AVAILABLE(macos(13.1), ios(16.2), macCatalyst(16.2), tvos(16.2)) = 16777216,
    MPSDataTypeComplexFloat32 API_AVAILABLE(macos(13.1), ios(16.2), macCatalyst(16.2), tvos(13.1)) = MPSDataTypeFloatBit | MPSDataTypeComplexBit | 64,
    MPSDataTypeComplexFloat16 API_AVAILABLE(macos(13.1), ios(16.2), macCatalyst(16.2), tvos(13.1)) = MPSDataTypeFloatBit | MPSDataTypeComplexBit | 32,
    MPSDataTypeSignedBit API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 536870912,
    MPSDataTypeIntBit __attribute__((deprecated("No longer supported."))) = MPSDataTypeSignedBit,
    MPSDataTypeInt2 API_AVAILABLE(macos(15.4), ios(18.4), macCatalyst(18.4), tvos(18.4), visionos(2.4)) = MPSDataTypeSignedBit | 2,
    MPSDataTypeInt4 API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0)) = MPSDataTypeSignedBit | 4,
    MPSDataTypeInt8 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MPSDataTypeSignedBit | 8,
    MPSDataTypeInt16 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MPSDataTypeSignedBit | 16,
    MPSDataTypeInt32 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MPSDataTypeSignedBit | 32,
    MPSDataTypeInt64 API_AVAILABLE(macos(11.0), ios(14.1), macCatalyst(14.1), tvos(14.1)) = MPSDataTypeSignedBit | 64,
    MPSDataTypeUInt2 API_AVAILABLE(macos(15.4), ios(18.4), macCatalyst(18.4), tvos(18.4), visionos(2.4)) = 2,
    MPSDataTypeUInt4 API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0)) = 4,
    MPSDataTypeUInt8 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 8,
    MPSDataTypeUInt16 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 16,
    MPSDataTypeUInt32 API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = 32,
    MPSDataTypeUInt64 API_AVAILABLE(macos(11.0), ios(14.1), macCatalyst(14.1), tvos(14.1)) = 64,
    MPSDataTypeAlternateEncodingBit API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 2147483648U,
    MPSDataTypeBool API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = MPSDataTypeAlternateEncodingBit | 8,
    MPSDataTypeBFloat16 API_AVAILABLE(macos(14.0), ios(16.0), tvos(16.0)) = MPSDataTypeAlternateEncodingBit | MPSDataTypeFloat16,
    MPSDataTypeComplexBFloat16 API_AVAILABLE(macos(26.3), ios(26.3), tvos(26.3), visionos(26.3)) = MPSDataTypeAlternateEncodingBit | MPSDataTypeFloatBit | MPSDataTypeComplexBit | 32,
    MPSDataTypeNormalizedBit API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1073741824,
    MPSDataTypeUnorm1 API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = MPSDataTypeNormalizedBit | 1,
    MPSDataTypeUnorm8 API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = MPSDataTypeNormalizedBit | 8
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSAliasingStrategy : NSUInteger;
typedef enum MPSAliasingStrategy MPSAliasingStrategy;

enum MPSAliasingStrategy : NSUInteger {
    MPSAliasingStrategyDefault API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("default"))) = 0,
    MPSAliasingStrategyDontCare = MPSAliasingStrategyDefault,
    MPSAliasingStrategyShallAlias API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 1UL << 0,
    MPSAliasingStrategyShallNotAlias API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 1UL << 1,
    MPSAliasingStrategyAliasingReserved = MPSAliasingStrategyShallAlias | MPSAliasingStrategyShallNotAlias,
    MPSAliasingStrategyPreferTemporaryMemory API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 1UL << 2,
    MPSAliasingStrategyPreferNonTemporaryMemory API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 1UL << 3
};

typedef struct {
    NSInteger x;
    NSInteger y;
    NSInteger z;
} MPSOffset;

struct MPSOrigin {
    double x;
    double y;
    double z;
};
typedef struct MPSOrigin MPSOrigin;

struct MPSSize {
    double width;
    double height;
    double depth;
};
typedef struct MPSSize MPSSize;

struct MPSDimensionSlice {
    NSUInteger start;
    NSUInteger length;
};
typedef struct MPSDimensionSlice MPSDimensionSlice;

struct MPSRegion {
    MPSOrigin origin;
    MPSSize size;
};
typedef struct MPSRegion MPSRegion;

struct MPSScaleTransform {
    double scaleX;
    double scaleY;
    double translateX;
    double translateY;
};
typedef struct MPSScaleTransform MPSScaleTransform;

struct MPSImageCoordinate {
    NSUInteger x;
    NSUInteger y;
    NSUInteger channel;
};
typedef struct MPSImageCoordinate MPSImageCoordinate;

struct MPSImageRegion {
    MPSImageCoordinate offset;
    MPSImageCoordinate size;
};
typedef struct MPSImageRegion MPSImageRegion;
extern const MTLRegion MPSRectNoClip API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));

@protocol MPSDeviceProvider
- (id<MTLDevice>)mpsMTLDevice;
@end

typedef NSArray<NSNumber *> MPSShape;

#ifdef __cplusplus
}
#endif
