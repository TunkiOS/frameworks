#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFString.h>

/// The options of tone mapping as OpenEXR's viewers do it, each a number.
CG_EXTERN const CFStringRef _Nonnull kCGEXRToneMappingGammaDefog API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGEXRToneMappingGammaExposure API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGEXRToneMappingGammaKneeLow API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGEXRToneMappingGammaKneeHigh API_AVAILABLE(macos(15.0), ios(18.0));
