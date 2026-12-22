#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <Hypervisor/hv_gic_types.h>
#include <Hypervisor/hv_vcpu.h>
#include <Hypervisor/hv_vm_types.h>
#include <arm64/hv/hv_kern_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_create(hv_gic_config_t _Nonnull gic_config);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_spi(uint32_t intid, bool level);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_send_msi(hv_ipa_t address, uint32_t intid);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_distributor_reg(hv_gic_distributor_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_distributor_reg(hv_gic_distributor_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_redistributor_base(hv_vcpu_t vcpu, hv_ipa_t * _Nonnull redistributor_base_address);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_redistributor_reg(hv_vcpu_t vcpu, hv_gic_redistributor_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_redistributor_reg(hv_vcpu_t vcpu, hv_gic_redistributor_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_icc_reg(hv_vcpu_t vcpu, hv_gic_icc_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_icc_reg(hv_vcpu_t vcpu, hv_gic_icc_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_ich_reg(hv_vcpu_t vcpu, hv_gic_ich_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_ich_reg(hv_vcpu_t vcpu, hv_gic_ich_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_icv_reg(hv_vcpu_t vcpu, hv_gic_icv_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_icv_reg(hv_vcpu_t vcpu, hv_gic_icv_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_get_msi_reg(hv_gic_msi_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_msi_reg(hv_gic_msi_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_set_state(const void * _Nonnull gic_state_data, size_t gic_state_size);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0)) extern hv_return_t hv_gic_reset();
#endif

#ifdef __cplusplus
}
#endif
