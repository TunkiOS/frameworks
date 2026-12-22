#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) MPSGraphResizeMode : NSUInteger;
typedef enum MPSGraphResizeMode MPSGraphResizeMode;

enum MPSGraphResizeMode : NSUInteger {
    MPSGraphResizeNearest API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("nearest"))) = 0L,
    MPSGraphResizeBilinear API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L
};
#else

enum {
    MPSGraphResizeNearest API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 0L,
    MPSGraphResizeBilinear API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MPSGraphResizeNearestRoundingMode : NSUInteger;
typedef enum MPSGraphResizeNearestRoundingMode MPSGraphResizeNearestRoundingMode;

enum MPSGraphResizeNearestRoundingMode : NSUInteger {
    MPSGraphResizeNearestRoundingModeRoundPreferCeil API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("roundPreferCeil"))) = 0L,
    MPSGraphResizeNearestRoundingModeRoundPreferFloor API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 1L,
    MPSGraphResizeNearestRoundingModeCeil API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 2L,
    MPSGraphResizeNearestRoundingModeFloor API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 3L,
    MPSGraphResizeNearestRoundingModeRoundToEven API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 4L,
    MPSGraphResizeNearestRoundingModeRoundToOdd API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 5L
};
#else
typedef NSUInteger MPSGraphResizeNearestRoundingMode;

enum {
    MPSGraphResizeNearestRoundingModeRoundPreferCeil API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 0L,
    MPSGraphResizeNearestRoundingModeRoundPreferFloor API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 1L,
    MPSGraphResizeNearestRoundingModeCeil API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 2L,
    MPSGraphResizeNearestRoundingModeFloor API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) = 3L,
    MPSGraphResizeNearestRoundingModeRoundToEven API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 4L,
    MPSGraphResizeNearestRoundingModeRoundToOdd API_AVAILABLE(macos(13.2), ios(16.3), tvos(16.3)) = 5L
};
#endif
#ifdef __OBJC__

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphResizeOps)
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor size:(nonnull MPSShape *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name __attribute__((swift_name("resize(_:size:mode:centerResult:alignCorners:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) __attribute__((swift_name("resize(_:sizeTensor:mode:centerResult:alignCorners:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resize(_:sizeTensor:mode:centerResult:alignCorners:name:)")));
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("resizeNearest(_:sizeTensor:nearestRoundingMode:centerResult:alignCorners:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resizeNearest(_:sizeTensor:nearestRoundingMode:centerResult:alignCorners:name:)")));
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("resizeBilinear(_:sizeTensor:centerResult:alignCorners:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resizeBilinear(_:sizeTensor:centerResult:alignCorners:name:)")));
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset mode:(MPSGraphResizeMode)mode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("resize(_:sizeTensor:scaleOffsetTensor:mode:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset mode:(MPSGraphResizeMode)mode name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resize(_:sizeTensor:scaleTensor:offsetTenor:mode:name:)")));
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("resizeNearest(_:sizeTensor:scaleOffsetTensor:nearestRoundingMode:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeNearestWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resizeNearest(_:sizeTensor:scaleTensor:offsetTensor:nearestRoundingMode:name:)")));
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) __attribute__((swift_name("resizeBilinear(_:sizeTensor:scaleOffsetTensor:layout:name:)")));
- (nonnull MPSGraphTensor *)resizeBilinearWithTensor:(nonnull MPSGraphTensor *)imagesTensor sizeTensor:(nonnull MPSGraphTensor *)size scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("resizeBilinear(_:sizeTensor:scaleTensor:offsetTensor:name:)")));
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input mode:(MPSGraphResizeMode)mode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input centerResult:(BOOL)centerResult alignCorners:(BOOL)alignCorners layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset mode:(MPSGraphResizeMode)mode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)resizeWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset mode:(MPSGraphResizeMode)mode name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)resizeNearestWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset nearestRoundingMode:(MPSGraphResizeNearestRoundingMode)nearestRoundingMode name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleOffsetTensor:(nonnull MPSGraphTensor *)scaleOffset layout:(MPSGraphTensorNamedDataLayout)layout name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)resizeBilinearWithGradientTensor:(nonnull MPSGraphTensor *)gradient input:(nonnull MPSGraphTensor *)input scaleTensor:(nonnull MPSGraphTensor *)scale offsetTensor:(nonnull MPSGraphTensor *)offset name:(NSString * _Nullable)name API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@end

#else
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
#endif

#ifdef __cplusplus
}
#endif
