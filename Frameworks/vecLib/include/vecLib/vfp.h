#pragma once
#include <os/availability.h>
#include <vecLib/vecLibTypes.h>
#include <stdint.h>
#include <TargetConditionals.h>
#include <os/availability.h>
#ifdef __x86_64__
#include <immintrin.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

extern vFloat vceilf(vFloat) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vfloorf(vFloat) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vtruncf(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vnintf(vFloat) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vintf(vFloat) API_DEPRECATED("No longer supported.", macos(10.5, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
#endif
extern vFloat vexpf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vexp2f(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vexpm1f(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vlogf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vlog2f(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vlog10f(vFloat) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vlog1pf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vlogbf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vscalbf(vFloat, vSInt32) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vpowf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vipowf(vFloat, vSInt32) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vsinf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vcosf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vsincosf(vFloat, vFloat * _Nonnull) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vtanf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vsinpif(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vcospif(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vtanpif(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vasinf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vacosf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vatanf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vatan2f(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vsinhf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vcoshf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vtanhf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vasinhf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vacoshf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vatanhf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vrecf(vFloat) API_AVAILABLE(macos(10.5), ios(6.0));
extern vFloat vsqrtf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vrsqrtf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vdivf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vfmodf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vremainderf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vremquof(vFloat, vFloat, vUInt32 * _Nonnull) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vfabsf(vFloat) API_AVAILABLE(macos(10.9), ios(6.0));
extern vFloat vcopysignf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vUInt32 vsignbitf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vnextafterf(vFloat, vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vUInt32 vclassifyf(vFloat) API_AVAILABLE(macos(10.0), ios(6.0));
extern vFloat vfabf(vFloat) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vtablelookup(vSInt32, uint32_t * _Nonnull) API_AVAILABLE(macos(10.0), ios(6.0));

#ifdef __cplusplus
}
#endif
