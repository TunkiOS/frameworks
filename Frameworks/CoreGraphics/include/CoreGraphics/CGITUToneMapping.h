#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFString.h>

/// The options of tone mapping by the ITU's recommendations, each a Boolean.
CG_EXTERN const CFStringRef _Nonnull kCGUse100nitsHLGOOTF API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGUseBT1886ForCoreVideoGamma API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGSkipBoostToHDR API_AVAILABLE(macos(15.0), ios(18.0));
CG_EXTERN const CFStringRef _Nonnull kCGUseLegacyHDREcosystem API_AVAILABLE(macos(15.1), ios(18.1));
