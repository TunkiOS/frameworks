#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOKitKeys.h>
#include <IOKit/OSMessageNotification.h>
#include <mach/kmod.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOCatalogAddDrivers = 1,
    kIOCatalogAddDriversNoMatch,
    kIOCatalogRemoveDrivers,
    kIOCatalogRemoveDriversNoMatch,
    kIOCatalogStartMatching__Removed,
    kIOCatalogRemoveKernelLinker__Removed,
    kIOCatalogKextdActive,
    kIOCatalogKextdFinishedLaunching,
    kIOCatalogResetDrivers,
    kIOCatalogResetDriversNoMatch
};

enum {
    kIOCatalogGetContents = 1,
    kIOCatalogGetModuleDemandList = 2,
    kIOCatalogGetCacheMissList = 3,
    kIOCatalogGetROMMkextList = 4
};

enum {
    kIOCatalogResetDefault = 1
};

enum {
    kIOCatalogModuleUnload = 1,
    kIOCatalogModuleTerminate,
    kIOCatalogServiceTerminate
};

#ifdef __cplusplus
}
#endif
