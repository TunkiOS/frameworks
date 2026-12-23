#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>
#include <Security/emmtype.h>
#include <Security/cssmspi.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_state_funcs {
    CSSM_RETURN (*cssm_GetAttachFunctions)(CSSM_MODULE_HANDLE, CSSM_SERVICE_MASK, void **, CSSM_GUID_PTR, CSSM_BOOL *);
    CSSM_RETURN (*cssm_ReleaseAttachFunctions)(CSSM_MODULE_HANDLE);
    CSSM_RETURN (*cssm_GetAppMemoryFunctions)(CSSM_MODULE_HANDLE, CSSM_UPCALLS_PTR);
    CSSM_RETURN (*cssm_IsFuncCallValid)(CSSM_MODULE_HANDLE, CSSM_PROC_ADDR, CSSM_PROC_ADDR, CSSM_PRIVILEGE, CSSM_PRIVILEGE *, CSSM_BITMASK, CSSM_BOOL *);
    CSSM_RETURN (*cssm_DeregisterManagerServices)(const CSSM_GUID *);
    CSSM_RETURN (*cssm_DeliverModuleManagerEvent)(const CSSM_MANAGER_EVENT_NOTIFICATION *);
};
typedef struct cssm_state_funcs CSSM_STATE_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_state_funcs *CSSM_STATE_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_manager_registration_info {
    CSSM_RETURN (*Initialize)(uint32, uint32);
    CSSM_RETURN (*Terminate)(void);
    CSSM_RETURN (*RegisterDispatchTable)(CSSM_STATE_FUNCS_PTR);
    CSSM_RETURN (*DeregisterDispatchTable)(void);
    CSSM_RETURN (*EventNotifyManager)(const CSSM_MANAGER_EVENT_NOTIFICATION *);
    CSSM_RETURN (*RefreshFunctionTable)(CSSM_FUNC_NAME_ADDR_PTR, uint32);
};
typedef struct cssm_manager_registration_info CSSM_MANAGER_REGISTRATION_INFO API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_manager_registration_info *CSSM_MANAGER_REGISTRATION_INFO_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

enum {
    CSSM_HINT_NONE = 0,
    CSSM_HINT_ADDRESS_APP = 1 << 0,
    CSSM_HINT_ADDRESS_SP = 1 << 1
};

#ifdef __cplusplus
}
#endif
#endif
