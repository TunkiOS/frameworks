/*
 * Sessions: a connection to a service, with separate handlers for messages
 * and for its end. See xpc_session_t in Apple's documentation. A function
 * that fails gives NULL or false, and an error, which is the caller's to
 * release, through its last argument.
 */
#ifndef _SYSROOT_XPC_SESSION_H
#define _SYSROOT_XPC_SESSION_H

#include <xpc/peer_requirement.h>
#include <xpc/rich_error.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_CLASS(xpc_session);
_SYSROOT_XPC_TYPE(session)
#define XPC_TYPE_SESSION (&_xpc_type_session)

/* A session starts active, unless it is told to wait for
 * xpc_session_activate(); the last is for a name that only root's jobs have. */
typedef enum __attribute__((__flag_enum__, __enum_extensibility__(open))) : uint64_t {
    XPC_SESSION_CREATE_NONE = 0,
    XPC_SESSION_CREATE_INACTIVE = 1,
    XPC_SESSION_CREATE_MACH_PRIVILEGED = 2
} xpc_session_create_flags_t _SYSROOT_XPC_OVERLAID;

/* To an XPC service of the program's, and to a name in launchd. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_session_t _Nullable
xpc_session_create_xpc_service(const char *service, dispatch_queue_t _Nullable queue,
                               xpc_session_create_flags_t options,
                               xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_session_t _Nullable
xpc_session_create_mach_service(const char *service, dispatch_queue_t _Nullable queue,
                                xpc_session_create_flags_t options,
                                xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;

/* What an inactive one is given: a queue, and handlers for messages from the
 * other side and for the end, with its reason. */
OS_EXPORT void xpc_session_set_target_queue(xpc_session_t session, dispatch_queue_t _Nullable queue)
    _SYSROOT_XPC_OVERLAID;
#ifdef __BLOCKS__
typedef void (^xpc_session_incoming_message_handler_t)(xpc_object_t message) _SYSROOT_XPC_OVERLAID;
typedef void (^xpc_session_cancel_handler_t)(xpc_rich_error_t error) _SYSROOT_XPC_OVERLAID;
OS_EXPORT void xpc_session_set_incoming_message_handler(xpc_session_t session,
                                                        xpc_session_incoming_message_handler_t handler)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT void xpc_session_set_cancel_handler(xpc_session_t session, xpc_session_cancel_handler_t handler)
    _SYSROOT_XPC_OVERLAID;
#endif

/* What the other side's signature has to be: a requirement in the language
 * of codesign(1), for 0 or an error, or an object. */
OS_EXPORT int xpc_session_set_peer_code_signing_requirement(xpc_session_t session, const char *requirement)
    OS_WARN_RESULT;
OS_EXPORT void xpc_session_set_peer_requirement(xpc_session_t session, xpc_peer_requirement_t requirement)
    _SYSROOT_XPC_OVERLAID;

/* Starting it, and ending it, which has to be done before the last release. */
OS_EXPORT bool xpc_session_activate(xpc_session_t session,
                                    xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT void xpc_session_cancel(xpc_session_t session) _SYSROOT_XPC_OVERLAID;

/* Sending a message: and no more, for NULL or an error; to wait for the
 * reply; and to call the handler with the reply or an error. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_rich_error_t _Nullable xpc_session_send_message(xpc_session_t session,
                                                                                 xpc_object_t message)
    OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t _Nullable
xpc_session_send_message_with_reply_sync(xpc_session_t session, xpc_object_t message,
                                         xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;
#ifdef __BLOCKS__
typedef void (^xpc_session_reply_handler_t)(xpc_object_t _Nullable reply, xpc_rich_error_t _Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT void xpc_session_send_message_with_reply_async(xpc_session_t session, xpc_object_t message,
                                                         xpc_session_reply_handler_t handler) _SYSROOT_XPC_OVERLAID;
#endif

/* A text to print, which free(3) takes. */
OS_EXPORT char *_Nullable xpc_session_copy_description(xpc_session_t session) OS_WARN_RESULT _SYSROOT_XPC_OVERLAID;

OS_ASSUME_NONNULL_END

#endif
