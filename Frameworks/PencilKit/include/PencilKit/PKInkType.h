#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *PKInkType __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(13.0)) __attribute__((swift_private));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(10.15)) extern const PKInkType PKInkTypePen;
API_AVAILABLE(ios(13.0), macos(10.15)) extern const PKInkType PKInkTypePencil;
API_AVAILABLE(ios(13.0), macos(10.15)) extern const PKInkType PKInkTypeMarker;
API_AVAILABLE(ios(17.0), macos(14.0)) extern const PKInkType PKInkTypeMonoline;
API_AVAILABLE(ios(17.0), macos(14.0)) extern const PKInkType PKInkTypeFountainPen;
API_AVAILABLE(ios(17.0), macos(14.0)) extern const PKInkType PKInkTypeWatercolor;
API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) extern const PKInkType PKInkTypeReed;
API_AVAILABLE(ios(17.0), macos(14.0)) extern const PKInkType PKInkTypeCrayon;

#ifdef __cplusplus
}
#endif
