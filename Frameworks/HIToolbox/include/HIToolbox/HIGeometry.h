/// Points, sizes, rectangles and coordinate space conversion for HIToolbox.
#ifndef __HIGEOMETRY__
#define __HIGEOMETRY__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The HI point type.
typedef CGPoint HIPoint;

/// The HI size type.
typedef CGSize HISize;

/// The HI rect type.
typedef CGRect HIRect;

/// The HI coordinate space type.
typedef UInt32 HICoordinateSpace;

/// HI coord space values.
enum {
    /// HI coord space: 72 DPI global.
    kHICoordSpace72DPIGlobal = 1,
    /// HI coord space: screen pixel.
    kHICoordSpaceScreenPixel = 2,
    /// HI coord space: window.
    kHICoordSpaceWindow = 3,
    /// HI coord space: view.
    kHICoordSpaceView = 4
};

/// Converts the HI point.
extern void HIPointConvert(HIPoint *ioPoint, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Converts the HI rect.
extern void HIRectConvert(HIRect *ioRect, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Sizes convert (HI).
extern void HISizeConvert(HISize *ioSize, HICoordinateSpace inSourceSpace, void *inSourceObject, HICoordinateSpace inDestinationSpace, void *inDestinationObject) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

#if !__LP64__

/// The scale from points to the screen's pixels.
extern CGFloat HIGetScaleFactor(void);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __HIGEOMETRY__ */
