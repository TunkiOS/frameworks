#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>
#include <Security/cssmkrapi.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_spi_kr_funcs {
    CSSM_RETURN (*RegistrationRequest)(CSSM_KRSP_HANDLE, CSSM_CC_HANDLE, const CSSM_CONTEXT *, const SecAsn1Item *, const CSSM_ACCESS_CREDENTIALS *, CSSM_KR_POLICY_FLAGS, sint32 *, CSSM_HANDLE_PTR);
    CSSM_RETURN (*RegistrationRetrieve)(CSSM_KRSP_HANDLE, CSSM_HANDLE, sint32 *, CSSM_KR_PROFILE_PTR);
    CSSM_RETURN (*GenerateRecoveryFields)(CSSM_KRSP_HANDLE, CSSM_CC_HANDLE, const CSSM_CONTEXT *, CSSM_CC_HANDLE, const CSSM_CONTEXT *, const SecAsn1Item *, CSSM_KR_POLICY_FLAGS, CSSM_DATA_PTR);
    CSSM_RETURN (*ProcessRecoveryFields)(CSSM_KRSP_HANDLE, CSSM_CC_HANDLE, const CSSM_CONTEXT *, CSSM_CC_HANDLE, const CSSM_CONTEXT *, const SecAsn1Item *, CSSM_KR_POLICY_FLAGS, const SecAsn1Item *);
    CSSM_RETURN (*RecoveryRequest)(CSSM_KRSP_HANDLE, CSSM_CC_HANDLE, const CSSM_CONTEXT *, const SecAsn1Item *, const CSSM_ACCESS_CREDENTIALS *, sint32 *, CSSM_HANDLE_PTR);
    CSSM_RETURN (*RecoveryRetrieve)(CSSM_KRSP_HANDLE, CSSM_HANDLE, sint32 *, CSSM_HANDLE_PTR, uint32 *);
    CSSM_RETURN (*GetRecoveredObject)(CSSM_KRSP_HANDLE, CSSM_HANDLE, uint32, CSSM_CSP_HANDLE, const CSSM_RESOURCE_CONTROL_CONTEXT *, uint32, CSSM_KEY_PTR, CSSM_DATA_PTR);
    CSSM_RETURN (*RecoveryRequestAbort)(CSSM_KRSP_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*PassThrough)(CSSM_KRSP_HANDLE, CSSM_CC_HANDLE, const CSSM_CONTEXT *, CSSM_CC_HANDLE, const CSSM_CONTEXT *, uint32, const void *, void **);
};
typedef struct cssm_spi_kr_funcs CSSM_SPI_KR_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_spi_kr_funcs *CSSM_SPI_KR_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
