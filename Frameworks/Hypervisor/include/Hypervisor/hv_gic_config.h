#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_gic_types.h>
#include <Hypervisor/hv_vm_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) __attribute__((warn_unused_result(""))) extern hv_gic_config_t _Nonnull hv_gic_config_create(void);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_config_set_distributor_base(hv_gic_config_t _Nonnull config, hv_ipa_t distributor_base_address);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_config_set_redistributor_base(hv_gic_config_t _Nonnull config, hv_ipa_t redistributor_base_address);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_config_set_msi_region_base(hv_gic_config_t _Nonnull config, hv_ipa_t msi_region_base_address);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_config_set_msi_interrupt_range(hv_gic_config_t _Nonnull config, uint32_t msi_intid_base, uint32_t msi_intid_count);
#endif

#ifdef __cplusplus
}
#endif
