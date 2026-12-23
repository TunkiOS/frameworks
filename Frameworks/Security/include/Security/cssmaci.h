#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_spi_ac_funcs {
    CSSM_RETURN (*AuthCompute)(CSSM_AC_HANDLE, const CSSM_TUPLEGROUP *, const CSSM_TUPLEGROUP *, uint32, const CSSM_LIST *, const CSSM_LIST *, const CSSM_LIST *, CSSM_TUPLEGROUP_PTR);
    CSSM_RETURN (*PassThrough)(CSSM_AC_HANDLE, CSSM_TP_HANDLE, CSSM_CL_HANDLE, CSSM_CC_HANDLE, const CSSM_DL_DB_LIST *, uint32, const void *, void **);
};
typedef struct cssm_spi_ac_funcs CSSM_SPI_AC_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_spi_ac_funcs *CSSM_SPI_AC_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
