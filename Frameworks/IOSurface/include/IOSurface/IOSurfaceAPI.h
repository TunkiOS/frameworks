#pragma once
#include <os/availability.h>
#include <xpc/xpc.h>
#include <IOKit/IOKitLib.h>
#include <IOSurface/IOSurfaceBase.h>
#include <IOSurface/IOSurfaceTypes.h>
#include <IOSurface/IOSurfaceRef.h>

#ifdef __cplusplus
extern "C" {
#endif

xpc_object_t _Nonnull IOSurfaceCreateXPCObject(IOSurfaceRef _Nonnull aSurface) API_AVAILABLE(macos(10.7), ios(11.0), watchos(4.0), tvos(11.0));
IOSurfaceRef _Nullable IOSurfaceLookupFromXPCObject(xpc_object_t _Nonnull xobj) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.7), ios(11.0), watchos(4.0), tvos(11.0));

#ifdef __cplusplus
}
#endif
