#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/connection_group.h>
#include <Network/advertise_descriptor.h>
#include <Network/error.h>
#ifdef __OBJC__

@protocol OS_nw_listener <NSObject>
@end

/// Waits for connections that others make.
typedef NSObject<OS_nw_listener> *nw_listener_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_listener;
/// Waits for connections that others make.
typedef struct nw_listener *nw_listener_t;
#endif

/// What a listener is doing.
typedef enum {
    /// It hasn't started.
    nw_listener_state_invalid = 0,
    /// It waits for a network.
    nw_listener_state_waiting = 1,
    /// It takes connections.
    nw_listener_state_ready = 2,
    /// It can't go on.
    nw_listener_state_failed = 3,
    /// It was cancelled, and its blocks aren't called again.
    nw_listener_state_cancelled = 4
} nw_listener_state_t;
/// Makes a listener at a port, which is a number or the name of a service.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create_with_port(const char * _Nonnull port, nw_parameters_t _Nonnull parameters);
/// Makes a listener for a socket that launchd opened for the program.
API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, watchos, tvos) nw_listener_t _Nonnull nw_listener_create_with_launchd_key(nw_parameters_t _Nonnull parameters, const char * _Nonnull launchd_key);
/// Makes a listener at the local endpoint of the parameters, or at a port that the system takes.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create(nw_parameters_t _Nonnull parameters);
/// Makes a listener for the streams that the other side of a connection opens.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create_with_connection(nw_connection_t _Nonnull connection, nw_parameters_t _Nonnull parameters);
/// Sets the queue for the listener's blocks. That comes before the start.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_queue(nw_listener_t _Nonnull listener, dispatch_queue_t _Nonnull queue);
/// A block that gets the new state, with an error if there is one.
typedef void (^nw_listener_state_changed_handler_t)(nw_listener_state_t, nw_error_t _Nullable);
/// Sets the block that hears of the listener's states.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_state_changed_handler(nw_listener_t _Nonnull listener, nw_listener_state_changed_handler_t _Nullable handler);
/// A block that gets a new connection, which the program starts or cancels.
typedef void (^nw_listener_new_connection_handler_t)(nw_connection_t _Nonnull);
/// Sets the block that gets the connections.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_new_connection_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_handler_t _Nullable handler);
/// A block that gets a new group of connections.
typedef void (^nw_listener_new_connection_group_handler_t)(nw_connection_group_t _Nonnull);
/// Sets the block that gets groups of connections.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_listener_set_new_connection_group_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_group_handler_t _Nullable handler);

#define NW_LISTENER_INFINITE_CONNECTION_LIMIT UINT32_MAX

/// How many more connections the program wants.
API_AVAILABLE(macos(10.15), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_listener_get_new_connection_limit(nw_listener_t _Nonnull listener);
/// Sets how many more connections the program wants. Each new one takes one off.
API_AVAILABLE(macos(10.15), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_new_connection_limit(nw_listener_t _Nonnull listener, uint32_t new_connection_limit);
/// Sets the service that others can find the listener by.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_advertise_descriptor(nw_listener_t _Nonnull listener, nw_advertise_descriptor_t _Nullable advertise_descriptor);
#ifdef __OBJC__
/// A block that gets the service, and whether it is advertised now.
typedef void (^nw_listener_advertised_endpoint_changed_handler_t)(nw_endpoint_t _Nonnull __strong, bool);
#else
/// A block that gets the service, and whether it is advertised now.
typedef void (^nw_listener_advertised_endpoint_changed_handler_t)(nw_endpoint_t _Nonnull, bool);
#endif
/// Sets the block that hears whether the service is advertised.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_advertised_endpoint_changed_handler(nw_listener_t _Nonnull listener, nw_listener_advertised_endpoint_changed_handler_t _Nullable handler);
/// The port of the listener, or 0 before it is ready.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint16_t nw_listener_get_port(nw_listener_t _Nonnull listener);
/// Begins to take connections.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_start(nw_listener_t _Nonnull listener);
/// Stops taking connections, for good. Those that are there stay.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_cancel(nw_listener_t _Nonnull listener);

#ifdef __cplusplus
}
#endif
