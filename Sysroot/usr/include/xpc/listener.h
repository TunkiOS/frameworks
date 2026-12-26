/* Listeners: what a service gets its sessions from. See xpc_listener_t in
 * Apple's documentation. Errors are as <xpc/session.h>'s. */
#ifndef _SYSROOT_XPC_LISTENER_H
#define _SYSROOT_XPC_LISTENER_H

#include <xpc/session.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_CLASS(xpc_listener);

/* A listener starts active, unless it is told to wait for
 * xpc_listener_activate(). Whether its name is a Mach service's or the XPC
 * service's is found out, unless one of the last two says. */
typedef enum __attribute__((__flag_enum__, __enum_extensibility__(open))) : uint64_t {
    XPC_LISTENER_CREATE_NONE = 0,
    XPC_LISTENER_CREATE_INACTIVE = 1,
    XPC_LISTENER_CREATE_FORCE_MACH = 2,
    XPC_LISTENER_CREATE_FORCE_XPCSERVICE = 4
} xpc_listener_create_flags_t _SYSROOT_XPC_OVERLAID;

/* A new one, whose handler gets each peer's session while it is inactive:
 * to give it handlers of its own, or to turn it away with a reason. */
#ifdef __BLOCKS__
typedef void (^xpc_listener_incoming_session_handler_t)(xpc_session_t peer);
OS_EXPORT XPC_RETURNS_RETAINED xpc_listener_t _Nullable
xpc_listener_create(const char *service, dispatch_queue_t _Nullable queue, xpc_listener_create_flags_t options,
                    xpc_listener_incoming_session_handler_t handler,
                    xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;
#endif
OS_EXPORT void xpc_listener_reject_peer(xpc_session_t peer, const char *reason) _SYSROOT_XPC_OVERLAID;

/* What a peer's signature has to be, as for a session. */
OS_EXPORT int xpc_listener_set_peer_code_signing_requirement(xpc_listener_t listener, const char *requirement)
    OS_WARN_RESULT;
OS_EXPORT void xpc_listener_set_peer_requirement(xpc_listener_t listener, xpc_peer_requirement_t requirement)
    _SYSROOT_XPC_OVERLAID;

/* Starting it, and ending it, which has to be done before the last release. */
OS_EXPORT bool xpc_listener_activate(xpc_listener_t listener,
                                     xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT void xpc_listener_cancel(xpc_listener_t listener) _SYSROOT_XPC_OVERLAID;

/* A text to print, which free(3) takes. */
OS_EXPORT char *_Nullable xpc_listener_copy_description(xpc_listener_t listener) OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;

OS_ASSUME_NONNULL_END

#endif
