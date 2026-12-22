#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) MPSGraphScatterMode : NSInteger;
typedef enum MPSGraphScatterMode MPSGraphScatterMode;

enum MPSGraphScatterMode : NSInteger {
    MPSGraphScatterModeAdd API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) __attribute__((swift_name("add"))) = 0L,
    MPSGraphScatterModeSub API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphScatterModeMul API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphScatterModeDiv API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 3L,
    MPSGraphScatterModeMin API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 4L,
    MPSGraphScatterModeMax API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 5L,
    MPSGraphScatterModeSet API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 6L
};
#else

enum {
    MPSGraphScatterModeAdd API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 0L,
    MPSGraphScatterModeSub API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 1L,
    MPSGraphScatterModeMul API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 2L,
    MPSGraphScatterModeDiv API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 3L,
    MPSGraphScatterModeMin API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 4L,
    MPSGraphScatterModeMax API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 5L,
    MPSGraphScatterModeSet API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) = 6L
};
#endif
#ifdef __OBJC__

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(ScatterNDOps)
- (nonnull MPSGraphTensor *)scatterNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape batchDimensions:(NSUInteger)batchDimensions mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)scatterNDWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape batchDimensions:(NSUInteger)batchDimensions name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)scatterNDWithDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor batchDimensions:(NSUInteger)batchDimensions mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterNDWithData(_:updates:indices:batchDimensions:mode:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#else
int (MPSGraphTensor);
int (MPSGraphTensor);
#endif
#ifdef __OBJC__

@interface MPSGraph(MPSGraphScatterOps)
- (nonnull MPSGraphTensor *)scatterWithUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape axis:(NSInteger)axis mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatter(_:indices:shape:axis:mode:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)scatterWithDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor axis:(NSInteger)axis mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterWithData(_:updates:indices:axis:mode:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#else
int (MPSGraphTensor);
#endif
#ifdef __OBJC__

@interface MPSGraph(MPSGraphScatterAlongAxisOps)
- (nonnull MPSGraphTensor *)scatterAlongAxis:(NSInteger)axis withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterAlongAxis(_:updates:indices:shape:mode:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull MPSGraphTensor *)scatterAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withUpdatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor shape:(nonnull MPSShape *)shape mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterAlongAxisTensor(_:updates:indices:shape:mode:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull MPSGraphTensor *)scatterAlongAxis:(NSInteger)axis withDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterAlongAxis(_:data:updates:indices:mode:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull MPSGraphTensor *)scatterAlongAxisTensor:(nonnull MPSGraphTensor *)axisTensor withDataTensor:(nonnull MPSGraphTensor *)dataTensor updatesTensor:(nonnull MPSGraphTensor *)updatesTensor indicesTensor:(nonnull MPSGraphTensor *)indicesTensor mode:(MPSGraphScatterMode)mode name:(NSString * _Nullable)name __attribute__((swift_name("scatterAlongAxisTensor(_:data:updates:indices:mode:name:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
@end

#else
int (MPSGraphTensor);
int (MPSGraphTensor);
int (MPSGraphTensor);
#endif

#ifdef __cplusplus
}
#endif
