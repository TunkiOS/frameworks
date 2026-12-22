#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_interface <NSObject>
@end

typedef NSObject<OS_nw_interface> *nw_interface_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_interface;
typedef struct nw_interface *nw_interface_t;
#endif

typedef enum {
    nw_interface_type_other = 0,
    nw_interface_type_wifi = 1,
    nw_interface_type_cellular = 2,
    nw_interface_type_wired = 3,
    nw_interface_type_loopback = 4
} nw_interface_type_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_interface_type_t nw_interface_get_type(nw_interface_t _Nonnull interface);

typedef enum {
    nw_interface_radio_type_unknown = 0,
    nw_interface_radio_type_wifi_b = 1,
    nw_interface_radio_type_wifi_a = 2,
    nw_interface_radio_type_wifi_g = 3,
    nw_interface_radio_type_wifi_n = 4,
    nw_interface_radio_type_wifi_ac = 5,
    nw_interface_radio_type_wifi_ax = 6,
    nw_interface_radio_type_cell_lte = 128,
    nw_interface_radio_type_cell_endc_sub6 = 129,
    nw_interface_radio_type_cell_endc_mmw = 130,
    nw_interface_radio_type_cell_nr_sa_sub6 = 131,
    nw_interface_radio_type_cell_nr_sa_mmw = 132,
    nw_interface_radio_type_cell_wcdma = 133,
    nw_interface_radio_type_cell_gsm = 134,
    nw_interface_radio_type_cell_cdma = 135,
    nw_interface_radio_type_cell_evdo = 136
} nw_interface_radio_type_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_interface_get_name(nw_interface_t _Nonnull interface);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint32_t nw_interface_get_index(nw_interface_t _Nonnull interface);

#ifdef __cplusplus
}
#endif
