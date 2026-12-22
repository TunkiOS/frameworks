#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <arm64/hv/hv_kern_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_sme_config_get_max_svl_bytes(size_t * _Nonnull value);
#endif

#ifdef __cplusplus
}
#endif
