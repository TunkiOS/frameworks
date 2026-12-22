#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_gic_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) __attribute__((warn_unused_result(""))) extern hv_gic_state_t _Nonnull hv_gic_state_create(void);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_state_get_size(hv_gic_state_t _Nonnull state, size_t * _Nonnull gic_state_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_state_get_data(hv_gic_state_t _Nonnull state, void * _Nonnull gic_state_data);
#endif

#ifdef __cplusplus
}
#endif
