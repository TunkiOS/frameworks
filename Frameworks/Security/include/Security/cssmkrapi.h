#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>

typedef uint32 CSSM_KRSP_HANDLE;

#ifdef __cplusplus
extern "C" {
#endif

struct cssm_kr_name {
    uint8 Type;
    uint8 Length;
    char *Name;
};
typedef struct cssm_kr_name CSSM_KR_NAME API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_kr_profile {
    CSSM_KR_NAME UserName;
    CSSM_CERTGROUP_PTR UserCertificate;
    CSSM_CERTGROUP_PTR KRSCertChain;
    uint8 LE_KRANum;
    CSSM_CERTGROUP_PTR LE_KRACertChainList;
    uint8 ENT_KRANum;
    CSSM_CERTGROUP_PTR ENT_KRACertChainList;
    uint8 INDIV_KRANum;
    CSSM_CERTGROUP_PTR INDIV_KRACertChainList;
    CSSM_DATA_PTR INDIV_AuthenticationInfo;
    uint32 KRSPFlags;
    CSSM_DATA_PTR KRSPExtensions;
};
typedef struct cssm_kr_profile CSSM_KR_PROFILE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_kr_profile *CSSM_KR_PROFILE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_kr_wrappedproductinfo {
    CSSM_VERSION StandardVersion;
    CSSM_STRING StandardDescription;
    CSSM_VERSION ProductVersion;
    CSSM_STRING ProductDescription;
    CSSM_STRING ProductVendor;
    uint32 ProductFlags;
};
typedef struct cssm_kr_wrappedproductinfo CSSM_KR_WRAPPEDPRODUCT_INFO API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_kr_wrappedproductinfo *CSSM_KR_WRAPPEDPRODUCT_INFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_krsubservice {
    uint32 SubServiceId;
    char *Description;
    CSSM_KR_WRAPPEDPRODUCT_INFO WrappedProduct;
};
typedef struct cssm_krsubservice CSSM_KRSUBSERVICE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_krsubservice *CSSM_KRSUBSERVICE_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint32 CSSM_KR_POLICY_TYPE;

#define CSSM_KR_INDIV_POLICY (0x00000001)
#define CSSM_KR_ENT_POLICY (0x00000002)
#define CSSM_KR_LE_MAN_POLICY (0x00000003)
#define CSSM_KR_LE_USE_POLICY (0x00000004)

typedef uint32 CSSM_KR_POLICY_FLAGS;

#define CSSM_KR_INDIV (0x00000001)
#define CSSM_KR_ENT (0x00000002)
#define CSSM_KR_LE_MAN (0x00000004)
#define CSSM_KR_LE_USE (0x00000008)
#define CSSM_KR_LE (CSSM_KR_LE_MAN | CSSM_KR_LE_USE)
#define CSSM_KR_OPTIMIZE (0x00000010)
#define CSSM_KR_DROP_WORKFACTOR (0x00000020)

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_kr_policy_list_item {
    struct kr_policy_list_item *next;
    CSSM_ALGORITHMS AlgorithmId;
    CSSM_ENCRYPT_MODE Mode;
    uint32 MaxKeyLength;
    uint32 MaxRounds;
    uint8 WorkFactor;
    CSSM_KR_POLICY_FLAGS PolicyFlags;
    CSSM_CONTEXT_TYPE AlgClass;
};
typedef struct cssm_kr_policy_list_item CSSM_KR_POLICY_LIST_ITEM API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_kr_policy_list_item *CSSM_KR_POLICY_LIST_ITEM_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_kr_policy_info {
    CSSM_BOOL krbNotAllowed;
    uint32 numberOfEntries;
    CSSM_KR_POLICY_LIST_ITEM *policyEntry;
};
typedef struct cssm_kr_policy_info CSSM_KR_POLICY_INFO API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_kr_policy_info *CSSM_KR_POLICY_INFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
