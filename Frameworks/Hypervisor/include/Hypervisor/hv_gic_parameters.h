#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <Hypervisor/hv_gic_types.h>
#include <arm64/hv/hv_kern_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_distributor_size(size_t * _Nonnull distributor_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_distributor_base_alignment(size_t * _Nonnull distributor_base_alignment);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_redistributor_region_size(size_t * _Nonnull redistributor_region_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_redistributor_size(size_t * _Nonnull redistributor_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_redistributor_base_alignment(size_t * _Nonnull redistributor_base_alignment);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_msi_region_size(size_t * _Nonnull msi_region_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_msi_region_base_alignment(size_t * _Nonnull msi_region_base_alignment);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_spi_interrupt_range(uint32_t * _Nonnull spi_intid_base, uint32_t * _Nonnull spi_intid_count);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_intid(hv_gic_intid_t interrupt, uint32_t * _Nonnull intid);
#endif

#ifdef __cplusplus
}
#endif
