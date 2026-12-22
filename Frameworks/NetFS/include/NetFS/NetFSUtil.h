#pragma once
#include <os/availability.h>
#include <NetFS/NetFS.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern char *NetFSCFStringtoCString(CFStringRef);

#ifdef __cplusplus
}
#endif
