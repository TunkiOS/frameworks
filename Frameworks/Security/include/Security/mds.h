#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>

typedef CSSM_DL_HANDLE MDS_HANDLE;
typedef CSSM_DL_DB_HANDLE MDS_DB_HANDLE API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) mds_funcs {
    CSSM_RETURN (*DbOpen)(MDS_HANDLE, const char *, const CSSM_NET_ADDRESS *, CSSM_DB_ACCESS_TYPE, const CSSM_ACCESS_CREDENTIALS *, const void *, CSSM_DB_HANDLE *);
    CSSM_RETURN (*DbClose)(MDS_DB_HANDLE);
    CSSM_RETURN (*GetDbNames)(MDS_HANDLE, CSSM_NAME_LIST_PTR *);
    CSSM_RETURN (*GetDbNameFromHandle)(MDS_DB_HANDLE, char **);
    CSSM_RETURN (*FreeNameList)(MDS_HANDLE, CSSM_NAME_LIST_PTR);
    CSSM_RETURN (*DataInsert)(MDS_DB_HANDLE, CSSM_DB_RECORDTYPE, const CSSM_DB_RECORD_ATTRIBUTE_DATA *, const SecAsn1Item *, CSSM_DB_UNIQUE_RECORD_PTR *);
    CSSM_RETURN (*DataDelete)(MDS_DB_HANDLE, const CSSM_DB_UNIQUE_RECORD *);
    CSSM_RETURN (*DataModify)(MDS_DB_HANDLE, CSSM_DB_RECORDTYPE, CSSM_DB_UNIQUE_RECORD_PTR, const CSSM_DB_RECORD_ATTRIBUTE_DATA *, const SecAsn1Item *, CSSM_DB_MODIFY_MODE);
    CSSM_RETURN (*DataGetFirst)(MDS_DB_HANDLE, const CSSM_QUERY *, CSSM_HANDLE_PTR, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR, CSSM_DATA_PTR, CSSM_DB_UNIQUE_RECORD_PTR *);
    CSSM_RETURN (*DataGetNext)(MDS_DB_HANDLE, CSSM_HANDLE, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR, CSSM_DATA_PTR, CSSM_DB_UNIQUE_RECORD_PTR *);
    CSSM_RETURN (*DataAbortQuery)(MDS_DB_HANDLE, CSSM_HANDLE);
    CSSM_RETURN (*DataGetFromUniqueRecordId)(MDS_DB_HANDLE, const CSSM_DB_UNIQUE_RECORD *, CSSM_DB_RECORD_ATTRIBUTE_DATA_PTR, CSSM_DATA_PTR);
    CSSM_RETURN (*FreeUniqueRecord)(MDS_DB_HANDLE, CSSM_DB_UNIQUE_RECORD_PTR);
    CSSM_RETURN (*CreateRelation)(MDS_DB_HANDLE, CSSM_DB_RECORDTYPE, const char *, uint32, const CSSM_DB_SCHEMA_ATTRIBUTE_INFO *, uint32, const CSSM_DB_SCHEMA_INDEX_INFO *);
    CSSM_RETURN (*DestroyRelation)(MDS_DB_HANDLE, CSSM_DB_RECORDTYPE);
};
typedef struct mds_funcs MDS_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct mds_funcs *MDS_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
CSSM_RETURN MDS_Initialize(const CSSM_GUID *pCallerGuid, const CSSM_MEMORY_FUNCS *pMemoryFunctions, MDS_FUNCS_PTR pDlFunctions, MDS_HANDLE *hMds) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
CSSM_RETURN MDS_Terminate(MDS_HANDLE MdsHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
CSSM_RETURN MDS_Install(MDS_HANDLE MdsHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
CSSM_RETURN MDS_Uninstall(MDS_HANDLE MdsHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
