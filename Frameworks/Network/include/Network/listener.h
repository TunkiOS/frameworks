#pragma once
#include <os/availability.h>
#include <Network/connection.h>
#include <Network/connection_group.h>
#include <Network/advertise_descriptor.h>
#include <Network/error.h>
#ifdef __OBJC__

@protocol OS_nw_listener <NSObject>
@end

typedef NSObject<OS_nw_listener> *nw_listener_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_listener;
typedef struct nw_listener *nw_listener_t;
#endif

typedef enum {
    nw_listener_state_invalid = 0,
    nw_listener_state_waiting = 1,
    nw_listener_state_ready = 2,
    nw_listener_state_failed = 3,
    nw_listener_state_cancelled = 4
} nw_listener_state_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create_with_port(const char * _Nonnull port, nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, watchos, tvos) nw_listener_t _Nonnull nw_listener_create_with_launchd_key(nw_parameters_t _Nonnull parameters, const char * _Nonnull launchd_key);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create(nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_listener_t _Nullable nw_listener_create_with_connection(nw_connection_t _Nonnull connection, nw_parameters_t _Nonnull parameters);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_queue(nw_listener_t _Nonnull listener, dispatch_queue_t _Nonnull queue);
typedef void (^nw_listener_state_changed_handler_t)(nw_listener_state_t, nw_error_t _Nullable);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_state_changed_handler(nw_listener_t _Nonnull listener, nw_listener_state_changed_handler_t _Nullable handler);
typedef void (^nw_listener_new_connection_handler_t)(nw_connection_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_new_connection_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_handler_t _Nullable handler);
typedef void (^nw_listener_new_connection_group_handler_t)(nw_connection_group_t _Nonnull);
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0)) void nw_listener_set_new_connection_group_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_group_handler_t _Nullable handler);

#define NW_LISTENER_INFINITE_CONNECTION_LIMIT UINT32_MAX

API_AVAILABLE(macos(10.15), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_listener_get_new_connection_limit(nw_listener_t _Nonnull listener);
API_AVAILABLE(macos(10.15), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_new_connection_limit(nw_listener_t _Nonnull listener, uint32_t new_connection_limit);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_advertise_descriptor(nw_listener_t _Nonnull listener, nw_advertise_descriptor_t _Nullable advertise_descriptor);
#ifdef __OBJC__
typedef void (^nw_listener_advertised_endpoint_changed_handler_t)(nw_endpoint_t _Nonnull __strong, bool);
#else
typedef void (^nw_listener_advertised_endpoint_changed_handler_t)(nw_endpoint_t _Nonnull, bool);
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_set_advertised_endpoint_changed_handler(nw_listener_t _Nonnull listener, nw_listener_advertised_endpoint_changed_handler_t _Nullable handler);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint16_t nw_listener_get_port(nw_listener_t _Nonnull listener);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_start(nw_listener_t _Nonnull listener);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_listener_cancel(nw_listener_t _Nonnull listener);

#ifdef __cplusplus
}
#endif
