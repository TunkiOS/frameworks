#pragma once
#include <os/availability.h>
#include <Network/path.h>
#include <Network/interface.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_path_monitor <NSObject>
@end

typedef NSObject<OS_nw_path_monitor> *nw_path_monitor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_path_monitor;
typedef struct nw_path_monitor *nw_path_monitor_t;
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_monitor_t _Nonnull nw_path_monitor_create(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_monitor_t _Nonnull nw_path_monitor_create_with_type(nw_interface_type_t required_interface_type);
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) nw_path_monitor_t _Nonnull nw_path_monitor_create_for_ethernet_channel(void);
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_path_monitor_prohibit_interface_type(nw_path_monitor_t _Nonnull monitor, nw_interface_type_t interface_type);
typedef void (^nw_path_monitor_cancel_handler_t)(void);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_cancel_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_cancel_handler_t _Nonnull cancel_handler);
typedef void (^nw_path_monitor_update_handler_t)(nw_path_t _Nonnull);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_update_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_update_handler_t _Nonnull update_handler);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_queue(nw_path_monitor_t _Nonnull monitor, dispatch_queue_t _Nonnull queue);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_start(nw_path_monitor_t _Nonnull monitor);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_cancel(nw_path_monitor_t _Nonnull monitor);

#ifdef __cplusplus
}
#endif
