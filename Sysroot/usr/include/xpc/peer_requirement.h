/* What the code signature of the other end of a connection, a session or a
 * listener has to be. */
#ifndef _SYSROOT_XPC_PEER_REQUIREMENT_H
#define _SYSROOT_XPC_PEER_REQUIREMENT_H

#include <xpc/rich_error.h>

OS_ASSUME_NONNULL_BEGIN

#if OS_OBJECT_SWIFT3
OS_SWIFT_UNAVAILABLE("use XPCPeerRequirement")
#endif
_SYSROOT_XPC_CLASS(xpc_peer_requirement);

/* An entitlement, of any value or of one; the same team as this program's,
 * or the system's own code, by a signing identifier or by any; and a
 * lightweight code requirement as a dictionary. NULL and an error if it
 * cannot be. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_peer_requirement_t _Nullable
xpc_peer_requirement_create_entitlement_exists(const char *entitlement,
                                               xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_peer_requirement_t _Nullable
xpc_peer_requirement_create_entitlement_matches_value(const char *entitlement, xpc_object_t value,
                                                      xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_peer_requirement_t _Nullable
xpc_peer_requirement_create_team_identity(const char *_Nullable signing_identifier,
                                          xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_peer_requirement_t _Nullable
xpc_peer_requirement_create_platform_identity(const char *_Nullable signing_identifier,
                                              xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;
OS_EXPORT XPC_RETURNS_RETAINED xpc_peer_requirement_t _Nullable
xpc_peer_requirement_create_lwcr(xpc_object_t requirement,
                                 xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;

/* Whether the sender of a message meets it. */
OS_EXPORT bool xpc_peer_requirement_match_received_message(xpc_peer_requirement_t requirement, xpc_object_t message,
                                                           xpc_rich_error_t _Nullable _SYSROOT_XPC_OWNED *_Nullable error)
    _SYSROOT_XPC_OVERLAID;

OS_ASSUME_NONNULL_END

#endif
