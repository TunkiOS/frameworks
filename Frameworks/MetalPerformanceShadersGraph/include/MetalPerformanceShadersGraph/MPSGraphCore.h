#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface MPSGraphObject : NSObject
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphType : MPSGraphObject <NSCopying>
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphShapedType : MPSGraphType
@property (readwrite, copy, atomic, nullable) MPSShape *shape;
@property (readwrite, atomic) MPSDataType dataType;
- (nonnull instancetype)initWithShape:(MPSShape * _Nullable)shape dataType:(MPSDataType)dataType;
- (BOOL)isEqualTo:(MPSGraphShapedType * _Nullable)object;
@end

enum __attribute__((enum_extensibility(open))) MPSGraphTensorNamedDataLayout : NSUInteger;
typedef enum MPSGraphTensorNamedDataLayout MPSGraphTensorNamedDataLayout;

enum MPSGraphTensorNamedDataLayout : NSUInteger {
    MPSGraphTensorNamedDataLayoutNCHW API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("NCHW"))) = 0L,
    MPSGraphTensorNamedDataLayoutNHWC API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphTensorNamedDataLayoutOIHW API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphTensorNamedDataLayoutHWIO API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 3L,
    MPSGraphTensorNamedDataLayoutCHW API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 4L,
    MPSGraphTensorNamedDataLayoutHWC API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 5L,
    MPSGraphTensorNamedDataLayoutHW API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 6L,
    MPSGraphTensorNamedDataLayoutNCDHW API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 7L,
    MPSGraphTensorNamedDataLayoutNDHWC API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 8L,
    MPSGraphTensorNamedDataLayoutOIDHW API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 9L,
    MPSGraphTensorNamedDataLayoutDHWIO API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 10L
};
enum __attribute__((enum_extensibility(open))) MPSGraphPaddingStyle : NSUInteger;
typedef enum MPSGraphPaddingStyle MPSGraphPaddingStyle;

enum MPSGraphPaddingStyle : NSUInteger {
    MPSGraphPaddingStyleExplicit API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("explicit"))) = 0L,
    MPSGraphPaddingStyleTF_VALID API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphPaddingStyleTF_SAME API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphPaddingStyleExplicitOffset API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 3L,
    MPSGraphPaddingStyleONNX_SAME_LOWER API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 4L
};
enum __attribute__((enum_extensibility(open))) MPSGraphPaddingMode : NSInteger;
typedef enum MPSGraphPaddingMode MPSGraphPaddingMode;

enum MPSGraphPaddingMode : NSInteger {
    MPSGraphPaddingModeConstant API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("constant"))) = 0L,
    MPSGraphPaddingModeReflect API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphPaddingModeSymmetric API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphPaddingModeClampToEdge API_AVAILABLE(macos(11.1), ios(15.0), tvos(15.0)) = 3L,
    MPSGraphPaddingModeZero API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 4L,
    MPSGraphPaddingModePeriodic API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 5L,
    MPSGraphPaddingModeAntiPeriodic API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 6L
};
enum __attribute__((enum_extensibility(open))) MPSGraphReductionMode : NSUInteger;
typedef enum MPSGraphReductionMode MPSGraphReductionMode;

enum MPSGraphReductionMode : NSUInteger {
    MPSGraphReductionModeMin API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 0L,
    MPSGraphReductionModeMax API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 1L,
    MPSGraphReductionModeSum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 2L,
    MPSGraphReductionModeProduct API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 3L,
    MPSGraphReductionModeArgumentMin API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 4L,
    MPSGraphReductionModeArgumentMax API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) = 5L
};

#ifdef __cplusplus
}
#endif
