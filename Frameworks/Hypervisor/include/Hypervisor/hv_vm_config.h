#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_vm_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

API_AVAILABLE(macos(13.0)) __attribute__((visibility("default"))) __attribute__((warn_unused_result(""))) extern hv_vm_config_t _Nonnull hv_vm_config_create(void);
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0)) extern hv_return_t hv_vm_config_get_max_ipa_size(uint32_t * _Nonnull ipa_bit_length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0)) extern hv_return_t hv_vm_config_get_default_ipa_size(uint32_t * _Nonnull ipa_bit_length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0)) extern hv_return_t hv_vm_config_set_ipa_size(hv_vm_config_t _Nonnull config, uint32_t ipa_bit_length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0)) extern hv_return_t hv_vm_config_get_ipa_size(hv_vm_config_t _Nonnull config, uint32_t * _Nonnull ipa_bit_length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_vm_config_get_el2_supported(bool * _Nonnull el2_supported);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_vm_config_get_el2_enabled(hv_vm_config_t _Nonnull config, bool * _Nonnull el2_enabled);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_vm_config_set_el2_enabled(hv_vm_config_t _Nonnull config, bool el2_enabled);

typedef enum : uint32_t {
    HV_IPA_GRANULE_4KB,
    HV_IPA_GRANULE_16KB
} hv_ipa_granule_t API_AVAILABLE(macos(26.0));
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0)) extern hv_return_t hv_vm_config_get_default_ipa_granule(hv_ipa_granule_t * _Nonnull granule);
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0)) extern hv_return_t hv_vm_config_get_ipa_granule(hv_vm_config_t _Nonnull config, hv_ipa_granule_t * _Nonnull granule);
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0)) extern hv_return_t hv_vm_config_set_ipa_granule(hv_vm_config_t _Nonnull config, hv_ipa_granule_t granule);
#endif

#ifdef __cplusplus
}
#endif
