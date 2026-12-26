/*
 * Connections: a channel for messages to another process, or a listener that
 * gets one for each peer. See xpc_connection_create(3). A connection starts
 * inactive, and needs an event handler, which gets messages and errors,
 * before xpc_connection_activate().
 */
#ifndef _SYSROOT_XPC_CONNECTION_H
#define _SYSROOT_XPC_CONNECTION_H

#include <bsm/audit.h>
#include <sys/types.h>
#include <xpc/base.h>
#include <xpc/peer_requirement.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_TYPE(connection)
#define XPC_TYPE_CONNECTION (&_xpc_type_connection)

/* What the handler gets besides messages, to compare by address: the peer
 * went away, and a new message may start it again; the connection is of no
 * use any more; the process is about to be ended; and the peer's signature
 * is not the one that was asked for. */
_SYSROOT_OS_DATA(const struct _xpc_dictionary_s _xpc_error_connection_interrupted)
_SYSROOT_OS_DATA(const struct _xpc_dictionary_s _xpc_error_connection_invalid)
_SYSROOT_OS_DATA(const struct _xpc_dictionary_s _xpc_error_termination_imminent)
_SYSROOT_OS_DATA(const struct _xpc_dictionary_s _xpc_error_peer_code_signing_requirement)
#define XPC_ERROR_CONNECTION_INTERRUPTED _SYSROOT_XPC_CONSTANT(_xpc_error_connection_interrupted)
#define XPC_ERROR_CONNECTION_INVALID _SYSROOT_XPC_CONSTANT(_xpc_error_connection_invalid)
#define XPC_ERROR_TERMINATION_IMMINENT _SYSROOT_XPC_CONSTANT(_xpc_error_termination_imminent)
#define XPC_ERROR_PEER_CODE_SIGNING_REQUIREMENT _SYSROOT_XPC_CONSTANT(_xpc_error_peer_code_signing_requirement)

/* An error is a dictionary, with a text under this key. */
_SYSROOT_OS_DATA(const char *const _xpc_error_key_description)
#define XPC_ERROR_KEY_DESCRIPTION _xpc_error_key_description

/* A connection to an XPC service of the program's, or without a name a
 * listener for those that get its endpoint; to a name in launchd, or the
 * listener for one, or to one that only root's jobs have; and to what an
 * endpoint stands for. */
#define XPC_CONNECTION_MACH_SERVICE_LISTENER 0x1
#define XPC_CONNECTION_MACH_SERVICE_PRIVILEGED 0x2
OS_EXPORT XPC_RETURNS_RETAINED xpc_connection_t xpc_connection_create(const char *_Nullable service,
                                                                      dispatch_queue_t _Nullable queue) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_connection_t
xpc_connection_create_mach_service(const char *service, dispatch_queue_t _Nullable queue, uint64_t options)
    OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_connection_t xpc_connection_create_from_endpoint(xpc_endpoint_t endpoint)
    OS_WARN_RESULT;

/* Its queue and its handler. */
OS_EXPORT void xpc_connection_set_target_queue(xpc_connection_t connection, dispatch_queue_t _Nullable queue);
#ifdef __BLOCKS__
OS_EXPORT void xpc_connection_set_event_handler(xpc_connection_t connection,
                                                _SYSROOT_XPC_CONCURRENT(xpc_handler_t) handler);
#endif

/* Starting it; holding its events up, each time until a resumption; and
 * ending it. */
OS_EXPORT void xpc_connection_activate(xpc_connection_t connection);
OS_EXPORT void xpc_connection_suspend(xpc_connection_t connection);
OS_EXPORT void xpc_connection_resume(xpc_connection_t connection);
OS_EXPORT void xpc_connection_cancel(xpc_connection_t connection);

/* Sending a message: and no more; to call the handler with the reply; to
 * wait for the reply. Instead of a reply comes an error. The barrier runs
 * once what was sent before it is on its way. */
OS_EXPORT void xpc_connection_send_message(xpc_connection_t connection, xpc_object_t message);
#ifdef __BLOCKS__
OS_EXPORT void xpc_connection_send_message_with_reply(xpc_connection_t connection, xpc_object_t message,
                                                      dispatch_queue_t _Nullable queue,
                                                      _SYSROOT_XPC_CONCURRENT(xpc_handler_t) handler);
OS_EXPORT void xpc_connection_send_barrier(xpc_connection_t connection, dispatch_block_t barrier);
#endif
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_connection_send_message_with_reply_sync(xpc_connection_t connection,
                                                                                       xpc_object_t message)
    OS_WARN_RESULT;

/* The name it was made with, and who the peer is: its user and group, its
 * process and its audit session. */
OS_EXPORT const char *_Nullable xpc_connection_get_name(xpc_connection_t connection) OS_WARN_RESULT;
OS_EXPORT uid_t xpc_connection_get_euid(xpc_connection_t connection) OS_WARN_RESULT;
OS_EXPORT gid_t xpc_connection_get_egid(xpc_connection_t connection) OS_WARN_RESULT;
OS_EXPORT pid_t xpc_connection_get_pid(xpc_connection_t connection) OS_WARN_RESULT;
OS_EXPORT au_asid_t xpc_connection_get_asid(xpc_connection_t connection) OS_WARN_RESULT;

/* A pointer kept with it, and a function that gets the pointer when the
 * connection goes away. */
typedef void (*xpc_finalizer_t)(void *_Nullable context);
OS_EXPORT void xpc_connection_set_context(xpc_connection_t connection, void *_Nullable context);
OS_EXPORT void *_Nullable xpc_connection_get_context(xpc_connection_t connection) OS_WARN_RESULT;
OS_EXPORT void xpc_connection_set_finalizer_f(xpc_connection_t connection, xpc_finalizer_t _Nullable finalizer);

/* What a peer's code signature has to be, set before activation: a
 * requirement in the language of codesign(1), an entitlement, a team, the
 * system's own, or a dictionary. 0, or an error. */
OS_EXPORT int xpc_connection_set_peer_code_signing_requirement(xpc_connection_t connection, const char *requirement)
    OS_WARN_RESULT;
OS_EXPORT int xpc_connection_set_peer_entitlement_exists_requirement(xpc_connection_t connection,
                                                                     const char *entitlement)
    OS_WARN_RESULT;
OS_EXPORT int xpc_connection_set_peer_entitlement_matches_value_requirement(xpc_connection_t connection,
                                                                            const char *entitlement, xpc_object_t value)
    OS_WARN_RESULT;
OS_EXPORT int xpc_connection_set_peer_team_identity_requirement(xpc_connection_t connection,
                                                                const char *_Nullable signing_identifier)
    OS_WARN_RESULT;
OS_EXPORT int xpc_connection_set_peer_platform_identity_requirement(xpc_connection_t connection,
                                                                    const char *_Nullable signing_identifier)
    OS_WARN_RESULT;
OS_EXPORT int xpc_connection_set_peer_lightweight_code_requirement(xpc_connection_t connection,
                                                                   xpc_object_t requirement)
    OS_WARN_RESULT;
OS_EXPORT void xpc_connection_set_peer_requirement(xpc_connection_t connection, xpc_peer_requirement_t requirement)
    _SYSROOT_XPC_OVERLAID;

/* Why it is of no use any more, as a text that free(3) takes. */
OS_EXPORT char *_Nullable xpc_connection_copy_invalidation_reason(xpc_connection_t connection) OS_WARN_RESULT;

OS_ASSUME_NONNULL_END

#endif
