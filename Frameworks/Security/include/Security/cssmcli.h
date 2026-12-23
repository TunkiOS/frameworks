#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_spi_cl_funcs {
    CSSM_RETURN (*CertCreateTemplate)(CSSM_CL_HANDLE, uint32, const CSSM_FIELD *, CSSM_DATA_PTR);
    CSSM_RETURN (*CertGetAllTemplateFields)(CSSM_CL_HANDLE, const SecAsn1Item *, uint32 *, CSSM_FIELD_PTR *);
    CSSM_RETURN (*CertSign)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *, const CSSM_FIELD *, uint32, CSSM_DATA_PTR);
    CSSM_RETURN (*CertVerify)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *, const SecAsn1Item *, const CSSM_FIELD *, uint32);
    CSSM_RETURN (*CertVerifyWithKey)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *);
    CSSM_RETURN (*CertGetFirstFieldValue)(CSSM_CL_HANDLE, const SecAsn1Item *, const SecAsn1Oid *, CSSM_HANDLE_PTR, uint32 *, CSSM_DATA_PTR *);
    CSSM_RETURN (*CertGetNextFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, CSSM_DATA_PTR *);
    CSSM_RETURN (*CertAbortQuery)(CSSM_CL_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*CertGetKeyInfo)(CSSM_CL_HANDLE, const SecAsn1Item *, CSSM_KEY_PTR *);
    CSSM_RETURN (*CertGetAllFields)(CSSM_CL_HANDLE, const SecAsn1Item *, uint32 *, CSSM_FIELD_PTR *);
    CSSM_RETURN (*FreeFields)(CSSM_CL_HANDLE, uint32, CSSM_FIELD_PTR *);
    CSSM_RETURN (*FreeFieldValue)(CSSM_CL_HANDLE, const SecAsn1Oid *, CSSM_DATA_PTR);
    CSSM_RETURN (*CertCache)(CSSM_CL_HANDLE, const SecAsn1Item *, CSSM_HANDLE_PTR);
    CSSM_RETURN (*CertGetFirstCachedFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, const SecAsn1Oid *, CSSM_HANDLE_PTR, uint32 *, CSSM_DATA_PTR *);
    CSSM_RETURN (*CertGetNextCachedFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, CSSM_DATA_PTR *);
    CSSM_RETURN (*CertAbortCache)(CSSM_CL_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*CertGroupToSignedBundle)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const CSSM_CERTGROUP *, const CSSM_CERT_BUNDLE_HEADER *, CSSM_DATA_PTR);
    CSSM_RETURN (*CertGroupFromVerifiedBundle)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const CSSM_CERT_BUNDLE *, const SecAsn1Item *, CSSM_CERTGROUP_PTR *);
    CSSM_RETURN (*CertDescribeFormat)(CSSM_CL_HANDLE, uint32 *, CSSM_OID_PTR *);
    CSSM_RETURN (*CrlCreateTemplate)(CSSM_CL_HANDLE, uint32, const CSSM_FIELD *, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlSetFields)(CSSM_CL_HANDLE, uint32, const CSSM_FIELD *, const SecAsn1Item *, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlAddCert)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *, uint32, const CSSM_FIELD *, const SecAsn1Item *, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlRemoveCert)(CSSM_CL_HANDLE, const SecAsn1Item *, const SecAsn1Item *, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlSign)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *, const CSSM_FIELD *, uint32, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlVerify)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *, const SecAsn1Item *, const CSSM_FIELD *, uint32);
    CSSM_RETURN (*CrlVerifyWithKey)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, const SecAsn1Item *);
    CSSM_RETURN (*IsCertInCrl)(CSSM_CL_HANDLE, const SecAsn1Item *, const SecAsn1Item *, CSSM_BOOL *);
    CSSM_RETURN (*CrlGetFirstFieldValue)(CSSM_CL_HANDLE, const SecAsn1Item *, const SecAsn1Oid *, CSSM_HANDLE_PTR, uint32 *, CSSM_DATA_PTR *);
    CSSM_RETURN (*CrlGetNextFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, CSSM_DATA_PTR *);
    CSSM_RETURN (*CrlAbortQuery)(CSSM_CL_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*CrlGetAllFields)(CSSM_CL_HANDLE, const SecAsn1Item *, uint32 *, CSSM_FIELD_PTR *);
    CSSM_RETURN (*CrlCache)(CSSM_CL_HANDLE, const SecAsn1Item *, CSSM_HANDLE_PTR);
    CSSM_RETURN (*IsCertInCachedCrl)(CSSM_CL_HANDLE, const SecAsn1Item *, CSSM_HANDLE, CSSM_BOOL *, CSSM_DATA_PTR);
    CSSM_RETURN (*CrlGetFirstCachedFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, const SecAsn1Item *, const SecAsn1Oid *, CSSM_HANDLE_PTR, uint32 *, CSSM_DATA_PTR *);
    CSSM_RETURN (*CrlGetNextCachedFieldValue)(CSSM_CL_HANDLE, CSSM_HANDLE, CSSM_DATA_PTR *);
    CSSM_RETURN (*CrlGetAllCachedRecordFields)(CSSM_CL_HANDLE, CSSM_HANDLE, const SecAsn1Item *, uint32 *, CSSM_FIELD_PTR *);
    CSSM_RETURN (*CrlAbortCache)(CSSM_CL_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*CrlDescribeFormat)(CSSM_CL_HANDLE, uint32 *, CSSM_OID_PTR *);
    CSSM_RETURN (*PassThrough)(CSSM_CL_HANDLE, CSSM_CC_HANDLE, uint32, const void *, void **);
};
typedef struct cssm_spi_cl_funcs CSSM_SPI_CL_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_spi_cl_funcs *CSSM_SPI_CL_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
