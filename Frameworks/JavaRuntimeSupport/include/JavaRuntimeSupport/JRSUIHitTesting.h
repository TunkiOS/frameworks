#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>
#import <JavaRuntimeSupport/JRSUIControl.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kJRSUI_PartHit_unknown API_UNAVAILABLE(ios) = -1,
    kJRSUI_PartHit_none API_UNAVAILABLE(ios) = 0,
    kJRSUI_PartHit_hit API_UNAVAILABLE(ios) = 1,
    kJRSUI_PartHit_thumb API_UNAVAILABLE(ios) = 2,
    kJRSUI_PartHit_trackMin API_UNAVAILABLE(ios) = 3,
    kJRSUI_PartHit_trackMax API_UNAVAILABLE(ios) = 4,
    kJRSUI_PartHit_arrowMin API_UNAVAILABLE(ios) = 5,
    kJRSUI_PartHit_arrowMax API_UNAVAILABLE(ios) = 6,
    kJRSUI_PartHit_arrowMaxInside API_UNAVAILABLE(ios) = 7,
    kJRSUI_PartHit_arrowMinInside API_UNAVAILABLE(ios) = 8
};
typedef CFIndex JRSUIPartHit API_UNAVAILABLE(ios);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios) JRSUIPartHit JRSUIControlGetHitPart(JRSUIRendererRef renderer, JRSUIControlRef control, CGRect bounds, CGPoint point);

#ifdef __cplusplus
}
#endif
