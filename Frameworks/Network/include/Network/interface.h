#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_interface <NSObject>
@end

/// A network interface.
typedef NSObject<OS_nw_interface> *nw_interface_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_interface;
/// A network interface.
typedef struct nw_interface *nw_interface_t;
#endif

/// The kinds of interfaces.
typedef enum {
    /// One of another kind, or not known.
    nw_interface_type_other = 0,
    /// Wi-Fi.
    nw_interface_type_wifi = 1,
    /// The mobile network.
    nw_interface_type_cellular = 2,
    /// A cable.
    nw_interface_type_wired = 3,
    /// The machine itself.
    nw_interface_type_loopback = 4
} nw_interface_type_t;
/// The kind of the interface.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_type_t nw_interface_get_type(nw_interface_t _Nonnull interface);

/// The kinds of radio networks.
typedef enum {
    /// None, or not known.
    nw_interface_radio_type_unknown = 0,
    /// Wi-Fi by 802.11b.
    nw_interface_radio_type_wifi_b = 1,
    /// Wi-Fi by 802.11a.
    nw_interface_radio_type_wifi_a = 2,
    /// Wi-Fi by 802.11g.
    nw_interface_radio_type_wifi_g = 3,
    /// Wi-Fi by 802.11n.
    nw_interface_radio_type_wifi_n = 4,
    /// Wi-Fi by 802.11ac.
    nw_interface_radio_type_wifi_ac = 5,
    /// Wi-Fi by 802.11ax.
    nw_interface_radio_type_wifi_ax = 6,
    /// LTE.
    nw_interface_radio_type_cell_lte = 128,
    /// 5G beside LTE, below 6 GHz.
    nw_interface_radio_type_cell_endc_sub6 = 129,
    /// 5G beside LTE, with millimeter waves.
    nw_interface_radio_type_cell_endc_mmw = 130,
    /// 5G alone, below 6 GHz.
    nw_interface_radio_type_cell_nr_sa_sub6 = 131,
    /// 5G alone, with millimeter waves.
    nw_interface_radio_type_cell_nr_sa_mmw = 132,
    /// WCDMA.
    nw_interface_radio_type_cell_wcdma = 133,
    /// GSM.
    nw_interface_radio_type_cell_gsm = 134,
    /// CDMA.
    nw_interface_radio_type_cell_cdma = 135,
    /// EV-DO.
    nw_interface_radio_type_cell_evdo = 136
} nw_interface_radio_type_t;
/// The name of the interface, such as `en0`.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_interface_get_name(nw_interface_t _Nonnull interface);
/// The number of the interface.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_interface_get_index(nw_interface_t _Nonnull interface);

#ifdef __cplusplus
}
#endif
