#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <Hypervisor/hv_vm_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_get_max_vcpu_count(uint32_t * _Nonnull max_vcpu_count);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_create(hv_vm_config_t _Nullable config);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_destroy(void);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_map(void * _Nonnull addr, hv_ipa_t ipa, size_t size, hv_memory_flags_t flags);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_unmap(hv_ipa_t ipa, size_t size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vm_protect(hv_ipa_t ipa, size_t size, hv_memory_flags_t flags);
#endif

#ifdef __cplusplus
}
#endif
