#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BEGestureType : NSInteger;
typedef enum BEGestureType BEGestureType;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos) BEGestureType : NSInteger {
    BEGestureTypeLoupe = 0,
    BEGestureTypeOneFingerTap = 1,
    BEGestureTypeDoubleTapAndHold = 2,
    BEGestureTypeDoubleTap = 3,
    BEGestureTypeOneFingerDoubleTap = 8,
    BEGestureTypeOneFingerTripleTap = 9,
    BEGestureTypeTwoFingerSingleTap = 10,
    BEGestureTypeTwoFingerRangedSelectGesture = 11,
    BEGestureTypeIMPhraseBoundaryDrag = 14,
    BEGestureTypeForceTouch = 15
};
enum __attribute__((enum_extensibility(open))) BESelectionTouchPhase : NSInteger;
typedef enum BESelectionTouchPhase BESelectionTouchPhase;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos) BESelectionTouchPhase : NSInteger {
    BESelectionTouchPhaseStarted,
    BESelectionTouchPhaseMoved,
    BESelectionTouchPhaseEnded,
    BESelectionTouchPhaseEndedMovingForward,
    BESelectionTouchPhaseEndedMovingBackward,
    BESelectionTouchPhaseEndedNotMoving
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) BESelectionFlags : NSUInteger;
typedef enum BESelectionFlags BESelectionFlags;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos) BESelectionFlags : NSUInteger {
    BESelectionFlagsNone = 0,
    BEWordIsNearTap = 1 << 0,
    BESelectionFlipped = 1 << 1,
    BEPhraseBoundaryChanged = 1 << 2
};

#ifdef __cplusplus
}
#endif
