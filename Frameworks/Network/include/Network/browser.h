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

typedef NSObject<OS_nw_browser> *nw_browser_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browser;
typedef struct nw_browser *nw_browser_t;
#endif

typedef enum {
    nw_browser_state_invalid = 0,
    nw_browser_state_ready = 1,
    nw_browser_state_failed = 2,
    nw_browser_state_cancelled = 3,
    nw_browser_state_waiting = 4
} nw_browser_state_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browser_t _Nonnull nw_browser_create(nw_browse_descriptor_t _Nonnull descriptor, nw_parameters_t _Nullable parameters);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_queue(nw_browser_t _Nonnull browser, dispatch_queue_t _Nonnull queue);
#ifdef __OBJC__
typedef void (^nw_browser_browse_results_changed_handler_t)(nw_browse_result_t _Nonnull __strong, nw_browse_result_t _Nonnull __strong, bool);
#else
typedef void (^nw_browser_browse_results_changed_handler_t)(nw_browse_result_t _Nonnull, nw_browse_result_t _Nonnull, bool);
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_browse_results_changed_handler(nw_browser_t _Nonnull browser, nw_browser_browse_results_changed_handler_t _Nullable handler);
typedef void (^nw_browser_state_changed_handler_t)(nw_browser_state_t, nw_error_t _Nullable);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_set_state_changed_handler(nw_browser_t _Nonnull browser, nw_browser_state_changed_handler_t _Nullable state_changed_handler);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_start(nw_browser_t _Nonnull browser);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browser_cancel(nw_browser_t _Nonnull browser);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_parameters_t _Nonnull nw_browser_copy_parameters(nw_browser_t _Nonnull browser);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_descriptor_t _Nonnull nw_browser_copy_browse_descriptor(nw_browser_t _Nonnull browser);

#ifdef __cplusplus
}
#endif
