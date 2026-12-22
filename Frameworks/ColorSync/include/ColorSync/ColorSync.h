#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncBase.h>
#include <ColorSync/ColorSyncHeadroomAdaptiveGainCurve.h>
#include <ColorSync/ColorSyncProfile.h>
#include <ColorSync/ColorSyncTransform.h>
#include <ColorSync/ColorSyncCMM.h>
#include <ColorSync/ColorSyncDevice.h>

#define COLORSYNC_API_VERSION 0x1B000000L

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern uint32_t ColorSyncAPIVersion(void);

#ifdef __cplusplus
}
#endif
