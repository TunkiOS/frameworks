#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <Hypervisor/hv_vcpu_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_create(hv_vcpu_t * _Nonnull vcpu, hv_vcpu_exit_t * _Nullable * _Nonnull exit, hv_vcpu_config_t _Nullable config);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_destroy(hv_vcpu_t vcpu);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_reg(hv_vcpu_t vcpu, hv_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_reg(hv_vcpu_t vcpu, hv_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_simd_fp_reg(hv_vcpu_t vcpu, hv_simd_fp_reg_t reg, hv_simd_fp_uchar16_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_simd_fp_reg(hv_vcpu_t vcpu, hv_simd_fp_reg_t reg, hv_simd_fp_uchar16_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_get_sme_state(hv_vcpu_t vcpu, hv_vcpu_sme_state_t * _Nonnull sme_state);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_set_sme_state(hv_vcpu_t vcpu, const hv_vcpu_sme_state_t * _Nonnull sme_state);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_get_sme_z_reg(hv_vcpu_t vcpu, hv_sme_z_reg_t reg, uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_set_sme_z_reg(hv_vcpu_t vcpu, hv_sme_z_reg_t reg, const uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_get_sme_p_reg(hv_vcpu_t vcpu, hv_sme_p_reg_t reg, uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_set_sme_p_reg(hv_vcpu_t vcpu, hv_sme_p_reg_t reg, const uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_get_sme_za_reg(hv_vcpu_t vcpu, uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_set_sme_za_reg(hv_vcpu_t vcpu, const uint8_t * _Nonnull value, size_t length);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_get_sme_zt0_reg(hv_vcpu_t vcpu, hv_sme_zt0_uchar64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.2)) extern hv_return_t hv_vcpu_set_sme_zt0_reg(hv_vcpu_t vcpu, const hv_sme_zt0_uchar64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_sys_reg(hv_vcpu_t vcpu, hv_sys_reg_t reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_sys_reg(hv_vcpu_t vcpu, hv_sys_reg_t reg, uint64_t value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) extern hv_return_t hv_vcpu_get_serror(hv_vcpu_t vcpu, bool * _Nonnull pending);
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) extern hv_return_t hv_vcpu_set_serror(hv_vcpu_t vcpu, bool pending);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_pending_interrupt(hv_vcpu_t vcpu, hv_interrupt_type_t type, bool * _Nonnull pending);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_pending_interrupt(hv_vcpu_t vcpu, hv_interrupt_type_t type, bool pending);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_trap_debug_exceptions(hv_vcpu_t vcpu, bool * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_trap_debug_exceptions(hv_vcpu_t vcpu, bool value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_trap_debug_reg_accesses(hv_vcpu_t vcpu, bool * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_trap_debug_reg_accesses(hv_vcpu_t vcpu, bool value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_run(hv_vcpu_t vcpu);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpus_exit(hv_vcpu_t * _Nonnull vcpus, uint32_t vcpu_count);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_exec_time(hv_vcpu_t vcpu, uint64_t * _Nonnull time);
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) extern hv_return_t hv_vcpu_get_wait_for_interrupt_time(hv_vcpu_t vcpu, uint64_t * _Nonnull time);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_vtimer_mask(hv_vcpu_t vcpu, bool * _Nonnull vtimer_is_masked);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_vtimer_mask(hv_vcpu_t vcpu, bool vtimer_is_masked);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_get_vtimer_offset(hv_vcpu_t vcpu, uint64_t * _Nonnull vtimer_offset);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_set_vtimer_offset(hv_vcpu_t vcpu, uint64_t vtimer_offset);
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0)) extern hv_return_t hv_vcpu_invalidate_tlb(hv_vcpu_t vcpu, hv_tlbi_op_t op, uint64_t param);
#endif

#ifdef __cplusplus
}
#endif
