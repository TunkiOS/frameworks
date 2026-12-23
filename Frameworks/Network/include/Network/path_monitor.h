#pragma once
#include <os/availability.h>
#include <Network/path.h>
#include <Network/interface.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_path_monitor <NSObject>
@end

/// Tells when the network changes.
typedef NSObject<OS_nw_path_monitor> *nw_path_monitor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_path_monitor;
/// Tells when the network changes.
typedef struct nw_path_monitor *nw_path_monitor_t;
#endif
/// Makes a monitor for all interfaces.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_monitor_t _Nonnull nw_path_monitor_create(void);
/// Makes a monitor for one kind of interface.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_path_monitor_t _Nonnull nw_path_monitor_create_with_type(nw_interface_type_t required_interface_type);
/// Makes a monitor for the interfaces that can have an Ethernet channel.
API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) nw_path_monitor_t _Nonnull nw_path_monitor_create_for_ethernet_channel(void);
/// Leaves out a kind of interface.
API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) void nw_path_monitor_prohibit_interface_type(nw_path_monitor_t _Nonnull monitor, nw_interface_type_t interface_type);
/// A block that is called when the monitor has stopped.
typedef void (^nw_path_monitor_cancel_handler_t)(void);
/// Sets the block that is called when the monitor has stopped.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_cancel_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_cancel_handler_t _Nonnull cancel_handler);
/// A block that gets the new path.
typedef void (^nw_path_monitor_update_handler_t)(nw_path_t _Nonnull);
/// Sets the block that gets the path at the start, and whenever it changes.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_update_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_update_handler_t _Nonnull update_handler);
/// Sets the queue for the monitor's blocks. That comes before the start.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_set_queue(nw_path_monitor_t _Nonnull monitor, dispatch_queue_t _Nonnull queue);
/// Starts to watch the network.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_start(nw_path_monitor_t _Nonnull monitor);
/// Stops watching the network, for good.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_path_monitor_cancel(nw_path_monitor_t _Nonnull monitor);

#ifdef __cplusplus
}
#endif
