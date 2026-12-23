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
CF_IMPLICIT_BRIDGING_ENABLED

/// An XPC object that has the surface's memory, for a message to another program. The caller releases it.
xpc_object_t _Nonnull IOSurfaceCreateXPCObject(IOSurfaceRef _Nonnull aSurface) API_AVAILABLE(macos(10.7), ios(11.0), watchos(4.0), tvos(11.0));
/// The surface that an XPC object has, or NULL if it has none. The caller releases it.
IOSurfaceRef _Nullable IOSurfaceLookupFromXPCObject(xpc_object_t _Nonnull xobj) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(10.7), ios(11.0), watchos(4.0), tvos(11.0));

CF_IMPLICIT_BRIDGING_DISABLED
#ifdef __cplusplus
}
#endif
