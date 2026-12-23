#pragma once
#include <os/availability.h>
#include <Network/parameters.h>
#include <Network/browse_descriptor.h>
#include <Network/browse_result.h>
#include <Network/error.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_browser <NSObject>
@end

/// Looks for services on the network.
typedef NSObject<OS_nw_browser> *nw_browser_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browser;
/// Looks for services on the network.
typedef struct nw_browser *nw_browser_t;
#endif

/// What a browser is doing.
typedef enum {
    /// It hasn't started.
    nw_browser_state_invalid = 0,
    /// It is looking for services.
    nw_browser_state_ready = 1,
    /// It can't go on.
    nw_browser_state_failed = 2,
    /// It was cancelled, and its blocks aren't called again.
    nw_browser_state_cancelled = 3,
    /// It waits for a network.
    nw_browser_state_waiting = 4
} nw_browser_state_t;
/// Makes a browser for the services that are described.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browser_t _Nonnull nw_browser_create(nw_browse_descriptor_t _Nonnull descriptor, nw_parameters_t _Nullable parameters);
/// Sets the queue for the browser's blocks. That comes before the start.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_queue(nw_browser_t _Nonnull browser, dispatch_queue_t _Nonnull queue);
#ifdef __OBJC__
/// A block that gets an old result, the new one, and whether that was the last change for now.
typedef void (^nw_browser_browse_results_changed_handler_t)(nw_browse_result_t _Nonnull __strong, nw_browse_result_t _Nonnull __strong, bool);
#else
/// A block that gets an old result, the new one, and whether that was the last change for now.
typedef void (^nw_browser_browse_results_changed_handler_t)(nw_browse_result_t _Nonnull, nw_browse_result_t _Nonnull, bool);
#endif
/// Sets the block that hears of services that come, go or change.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_browse_results_changed_handler(nw_browser_t _Nonnull browser, nw_browser_browse_results_changed_handler_t _Nullable handler);
/// A block that gets the new state, with an error if there is one.
typedef void (^nw_browser_state_changed_handler_t)(nw_browser_state_t, nw_error_t _Nullable);
/// Sets the block that hears of the browser's states.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_state_changed_handler(nw_browser_t _Nonnull browser, nw_browser_state_changed_handler_t _Nullable state_changed_handler);
/// Starts to look for services.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_start(nw_browser_t _Nonnull browser);
/// Stops looking for services, for good.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_cancel(nw_browser_t _Nonnull browser);
/// A copy of the parameters that the browser was made with.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_parameters_t _Nonnull nw_browser_copy_parameters(nw_browser_t _Nonnull browser);
/// The description of what the browser looks for.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_descriptor_t _Nonnull nw_browser_copy_browse_descriptor(nw_browser_t _Nonnull browser);

#ifdef __cplusplus
}
#endif
