#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/cssmtype.h>
#include <Security/cssmspi.h>

typedef CSSM_RETURN (*CSSM_SPI_ModuleEventHandler)(const CSSM_GUID *, void *, uint32, CSSM_SERVICE_TYPE, CSSM_MODULE_EVENT) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef uint32 CSSM_CONTEXT_EVENT;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    CSSM_CONTEXT_EVENT_CREATE = 1,
    CSSM_CONTEXT_EVENT_DELETE = 2,
    CSSM_CONTEXT_EVENT_UPDATE = 3
};

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_module_funcs {
    CSSM_SERVICE_TYPE ServiceType;
    uint32 NumberOfServiceFuncs;
    const CSSM_PROC_ADDR *ServiceFuncs;
};
typedef struct cssm_module_funcs CSSM_MODULE_FUNCS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_module_funcs *CSSM_MODULE_FUNCS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef void *(*CSSM_UPCALLS_MALLOC)(CSSM_HANDLE, size_t) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef void (*CSSM_UPCALLS_FREE)(CSSM_HANDLE, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef void *(*CSSM_UPCALLS_REALLOC)(CSSM_HANDLE, void *, size_t) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef void *(*CSSM_UPCALLS_CALLOC)(CSSM_HANDLE, size_t, size_t) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

struct API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) cssm_upcalls {
    CSSM_UPCALLS_MALLOC malloc_func;
    CSSM_UPCALLS_FREE free_func;
    CSSM_UPCALLS_REALLOC realloc_func;
    CSSM_UPCALLS_CALLOC calloc_func;
    CSSM_RETURN (*CcToHandle_func)(CSSM_CC_HANDLE, CSSM_MODULE_HANDLE_PTR);
    CSSM_RETURN (*GetModuleInfo_func)(CSSM_MODULE_HANDLE, CSSM_GUID_PTR, CSSM_VERSION_PTR, uint32 *, CSSM_SERVICE_TYPE *, CSSM_ATTACH_FLAGS *, CSSM_KEY_HIERARCHY *, CSSM_API_MEMORY_FUNCS_PTR, CSSM_FUNC_NAME_ADDR_PTR, uint32);
};
typedef struct cssm_upcalls CSSM_UPCALLS API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef struct cssm_upcalls *CSSM_UPCALLS_PTR API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
#endif
