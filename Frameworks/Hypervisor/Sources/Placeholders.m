// Placeholder bodies for what Hypervisor declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Hypervisor/Hypervisor.h>
#import <Hypervisor/hv.h>
#import <Hypervisor/hv_arch_vmx.h>
#import <Hypervisor/hv_arch_x86.h>
#import <Hypervisor/hv_base.h>
#import <Hypervisor/hv_error.h>
#import <Hypervisor/hv_gic.h>
#import <Hypervisor/hv_gic_config.h>
#import <Hypervisor/hv_gic_parameters.h>
#import <Hypervisor/hv_gic_state.h>
#import <Hypervisor/hv_gic_types.h>
#import <Hypervisor/hv_intr.h>
#import <Hypervisor/hv_sme_config.h>
#import <Hypervisor/hv_types.h>
#import <Hypervisor/hv_vcpu.h>
#import <Hypervisor/hv_vcpu_config.h>
#import <Hypervisor/hv_vcpu_types.h>
#import <Hypervisor/hv_vm.h>
#import <Hypervisor/hv_vm_allocate.h>
#import <Hypervisor/hv_vm_config.h>
#import <Hypervisor/hv_vm_types.h>
#import <Hypervisor/hv_vmx.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Hypervisor: %s is not implemented\n", name);
    abort();
}

#ifdef __x86_64__
hv_return_t hv_capability(hv_capability_t capability, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_gic_config_t _Nonnull hv_gic_config_create(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_config_set_distributor_base(hv_gic_config_t _Nonnull config, hv_ipa_t distributor_base_address) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_config_set_msi_interrupt_range(hv_gic_config_t _Nonnull config, uint32_t msi_intid_base, uint32_t msi_intid_count) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_config_set_msi_region_base(hv_gic_config_t _Nonnull config, hv_ipa_t msi_region_base_address) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_config_set_redistributor_base(hv_gic_config_t _Nonnull config, hv_ipa_t redistributor_base_address) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_create(hv_gic_config_t _Nonnull gic_config) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_distributor_base_alignment(size_t * _Nonnull distributor_base_alignment) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_distributor_reg(hv_gic_distributor_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_distributor_size(size_t * _Nonnull distributor_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_icc_reg(hv_vcpu_t vcpu, hv_gic_icc_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_ich_reg(hv_vcpu_t vcpu, hv_gic_ich_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_icv_reg(hv_vcpu_t vcpu, hv_gic_icv_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_intid(hv_gic_intid_t interrupt, uint32_t * _Nonnull intid) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_msi_reg(hv_gic_msi_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_msi_region_base_alignment(size_t * _Nonnull msi_region_base_alignment) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_msi_region_size(size_t * _Nonnull msi_region_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_redistributor_base(hv_vcpu_t vcpu, hv_ipa_t * _Nonnull redistributor_base_address) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_redistributor_base_alignment(size_t * _Nonnull redistributor_base_alignment) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_redistributor_reg(hv_vcpu_t vcpu, hv_gic_redistributor_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_redistributor_region_size(size_t * _Nonnull redistributor_region_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_redistributor_size(size_t * _Nonnull redistributor_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_get_spi_interrupt_range(uint32_t * _Nonnull spi_intid_base, uint32_t * _Nonnull spi_intid_count) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_reset(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_send_msi(hv_ipa_t address, uint32_t intid) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_distributor_reg(hv_gic_distributor_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_icc_reg(hv_vcpu_t vcpu, hv_gic_icc_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_ich_reg(hv_vcpu_t vcpu, hv_gic_ich_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_icv_reg(hv_vcpu_t vcpu, hv_gic_icv_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_msi_reg(hv_gic_msi_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_redistributor_reg(hv_vcpu_t vcpu, hv_gic_redistributor_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_spi(uint32_t intid, bool level) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_set_state(const void * _Nonnull gic_state_data, size_t gic_state_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_gic_state_t _Nonnull hv_gic_state_create(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_state_get_data(hv_gic_state_t _Nonnull state, void * _Nonnull gic_state_data) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_gic_state_get_size(hv_gic_state_t _Nonnull state, size_t * _Nonnull gic_state_size) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_sme_config_get_max_svl_bytes(size_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
uint64_t hv_tsc_clock(void) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_ctrl(hv_vcpuid_t vcpu, hv_apic_ctrl_t ctrls) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_get_state(hv_vcpuid_t vcpu, hv_apic_state_ext_t * _Nonnull state) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_lsc_enter_imm32(hv_vcpuid_t vcpu, uint64_t rip, unsigned int ilen, uint16_t cs, uint32_t imm32, uint64_t uva[_Nullable], unsigned int count) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_lsc_enter_r32(hv_vcpuid_t vcpu, bool is_load, uint64_t rip, unsigned int ilen, uint16_t cs, hv_x86_reg_t reg, uint64_t uva[_Nullable], unsigned int count) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_lsc_invalidate(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_put_state(hv_vcpuid_t vcpu, const hv_apic_state_ext_t * _Nonnull state) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_read(hv_vcpuid_t vcpu, uint32_t offset, uint32_t * _Nonnull data) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_trigger_lvt(hv_vcpuid_t vcpu, hv_apic_lvt_flavor_t flavor) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_apic_write(hv_vcpuid_t vcpu, uint32_t offset, uint32_t data, bool * _Nonnull no_side_effect) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_vcpu_config_t _Nonnull hv_vcpu_config_create(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_config_get_ccsidr_el1_sys_reg_values(hv_vcpu_config_t _Nonnull config, hv_cache_type_t cache_type, uint64_t values[_Nonnull 8]) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_config_get_feature_reg(hv_vcpu_config_t _Nonnull config, hv_feature_reg_t feature_reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_create(hv_vcpu_t * _Nonnull vcpu, hv_vcpu_exit_t * _Nullable * _Nonnull exit, hv_vcpu_config_t _Nullable config) { Stop(__func__); }
#else
hv_return_t hv_vcpu_create(hv_vcpuid_t * _Nonnull vcpu, hv_vcpu_options_t flags) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_destroy(hv_vcpu_t vcpu) { Stop(__func__); }
#else
hv_return_t hv_vcpu_destroy(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_enable_managed_msr(hv_vcpuid_t vcpu, uint32_t msr, bool enable) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_enable_native_msr(hv_vcpuid_t vcpu, uint32_t msr, bool enable) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_apic_access_read(hv_vcpuid_t vcpu, uint32_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_info(hv_vcpuid_t vcpu, hv_vm_exitinfo_t * _Nonnull code) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_init_ap(hv_vcpuid_t vcpu, bool is_actv[_Nonnull], unsigned int count) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_inject_excp(hv_vcpuid_t vcpu, uint8_t * _Nonnull vec, bool * _Nonnull valid, uint32_t * _Nonnull code, bool * _Nonnull restart) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_ioapic_eoi(hv_vcpuid_t vcpu, uint8_t * _Nonnull vec) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_exit_startup_ap(hv_vcpuid_t vcpu, bool is_actv[_Nonnull], unsigned int count, uint64_t * _Nonnull ap_rip) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_flush(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_exec_time(hv_vcpu_t vcpu, uint64_t * _Nonnull time) { Stop(__func__); }
#else
hv_return_t hv_vcpu_get_exec_time(hv_vcpuid_t vcpu, uint64_t * _Nonnull time) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_get_idle_time(hv_vcpuid_t vcpu, uint64_t * _Nonnull time) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_pending_interrupt(hv_vcpu_t vcpu, hv_interrupt_type_t type, bool * _Nonnull pending) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_reg(hv_vcpu_t vcpu, hv_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_serror(hv_vcpu_t vcpu, bool * _Nonnull pending) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_simd_fp_reg(hv_vcpu_t vcpu, hv_simd_fp_reg_t reg, hv_simd_fp_uchar16_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sme_p_reg(hv_vcpu_t vcpu, hv_sme_p_reg_t reg, uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sme_state(hv_vcpu_t vcpu, hv_vcpu_sme_state_t * _Nonnull sme_state) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sme_z_reg(hv_vcpu_t vcpu, hv_sme_z_reg_t reg, uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sme_za_reg(hv_vcpu_t vcpu, uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sme_zt0_reg(hv_vcpu_t vcpu, hv_sme_zt0_uchar64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_sys_reg(hv_vcpu_t vcpu, hv_sys_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_trap_debug_exceptions(hv_vcpu_t vcpu, bool * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_trap_debug_reg_accesses(hv_vcpu_t vcpu, bool * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_vtimer_mask(hv_vcpu_t vcpu, bool * _Nonnull vtimer_is_masked) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_vtimer_offset(hv_vcpu_t vcpu, uint64_t * _Nonnull vtimer_offset) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_get_wait_for_interrupt_time(hv_vcpu_t vcpu, uint64_t * _Nonnull time) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_inject_extint(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_interrupt(hv_vcpuid_t * _Nonnull vcpus, unsigned int vcpu_count) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_invalidate_tlb(hv_vcpu_t vcpu, hv_tlbi_op_t op, uint64_t param) { Stop(__func__); }
#else
hv_return_t hv_vcpu_invalidate_tlb(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_read_fpstate(hv_vcpuid_t vcpu, void * _Nonnull buffer, size_t size) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_read_msr(hv_vcpuid_t vcpu, uint32_t msr, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_read_register(hv_vcpuid_t vcpu, hv_x86_reg_t reg, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_run(hv_vcpu_t vcpu) { Stop(__func__); }
#else
hv_return_t hv_vcpu_run(hv_vcpuid_t vcpu) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_run_until(hv_vcpuid_t vcpu, uint64_t deadline) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_set_msr_access(hv_vcpuid_t vcpu, uint32_t msr, hv_msr_flags_t flags) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_pending_interrupt(hv_vcpu_t vcpu, hv_interrupt_type_t type, bool pending) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_reg(hv_vcpu_t vcpu, hv_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_serror(hv_vcpu_t vcpu, bool pending) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_simd_fp_reg(hv_vcpu_t vcpu, hv_simd_fp_reg_t reg, hv_simd_fp_uchar16_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sme_p_reg(hv_vcpu_t vcpu, hv_sme_p_reg_t reg, const uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sme_state(hv_vcpu_t vcpu, const hv_vcpu_sme_state_t * _Nonnull sme_state) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sme_z_reg(hv_vcpu_t vcpu, hv_sme_z_reg_t reg, const uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sme_za_reg(hv_vcpu_t vcpu, const uint8_t * _Nonnull value, size_t length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sme_zt0_reg(hv_vcpu_t vcpu, const hv_sme_zt0_uchar64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_set_space(hv_vcpuid_t vcpu, hv_vm_space_t asid) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_sys_reg(hv_vcpu_t vcpu, hv_sys_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_trap_debug_exceptions(hv_vcpu_t vcpu, bool value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_trap_debug_reg_accesses(hv_vcpu_t vcpu, bool value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_set_tsc_relative(hv_vcpuid_t vcpu, int64_t offset) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_vtimer_mask(hv_vcpu_t vcpu, bool vtimer_is_masked) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpu_set_vtimer_offset(hv_vcpu_t vcpu, uint64_t vtimer_offset) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_vmx_status(hv_vcpuid_t vcpu, uint32_t * _Nonnull status) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_write_fpstate(hv_vcpuid_t vcpu, void * _Nonnull buffer, size_t size) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_write_msr(hv_vcpuid_t vcpu, uint32_t msr, uint64_t value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vcpu_write_register(hv_vcpuid_t vcpu, hv_x86_reg_t reg, uint64_t value) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vcpus_exit(hv_vcpu_t * _Nonnull vcpus, uint32_t vcpu_count) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_add_pio_notifier(uint16_t addr, size_t size, uint32_t value, mach_port_t mach_port, hv_ion_flags_t flags) { Stop(__func__); }
#endif
hv_return_t hv_vm_allocate(void * _Nullable * _Nonnull uvap, size_t size, hv_allocate_flags_t flags) { Stop(__func__); }
#ifdef __x86_64__
hv_return_t hv_vm_atpic_assert_irq(int irq) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_atpic_deassert_irq(int irq) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_atpic_get_state(hv_atpic_state_ext_t * _Nonnull state, bool is_primary) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_atpic_port_read(int port, uint8_t * _Nonnull valuep) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_atpic_port_write(int port, uint8_t value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_atpic_put_state(const hv_atpic_state_ext_t * _Nonnull state, bool is_primary) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_vm_config_t _Nonnull hv_vm_config_create(void) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_default_ipa_granule(hv_ipa_granule_t * _Nonnull granule) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_default_ipa_size(uint32_t * _Nonnull ipa_bit_length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_el2_enabled(hv_vm_config_t _Nonnull config, bool * _Nonnull el2_enabled) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_el2_supported(bool * _Nonnull el2_supported) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_ipa_granule(hv_vm_config_t _Nonnull config, hv_ipa_granule_t * _Nonnull granule) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_ipa_size(hv_vm_config_t _Nonnull config, uint32_t * _Nonnull ipa_bit_length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_get_max_ipa_size(uint32_t * _Nonnull ipa_bit_length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_set_el2_enabled(hv_vm_config_t _Nonnull config, bool el2_enabled) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_set_ipa_granule(hv_vm_config_t _Nonnull config, hv_ipa_granule_t granule) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_config_set_ipa_size(hv_vm_config_t _Nonnull config, uint32_t ipa_bit_length) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_create(hv_vm_config_t _Nullable config) { Stop(__func__); }
#else
hv_return_t hv_vm_create(hv_vm_options_t flags) { Stop(__func__); }
#endif
hv_return_t hv_vm_deallocate(void * _Nonnull uva, size_t size) { Stop(__func__); }
hv_return_t hv_vm_destroy(void) { Stop(__func__); }
#ifndef __x86_64__
hv_return_t hv_vm_get_max_vcpu_count(uint32_t * _Nonnull max_vcpu_count) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_assert_irq(int intin) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_deassert_irq(int intin) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_get_state(hv_ioapic_state_ext_t * _Nonnull state) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_pulse_irq(int intin) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_put_state(const hv_ioapic_state_ext_t * _Nonnull state) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_read(hv_gpaddr_t gpa, uint32_t * _Nonnull datap) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_ioapic_write(hv_gpaddr_t gpa, uint32_t data) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_lapic_msi(uint64_t addr, uint64_t data) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_lapic_set_intr(hv_vcpuid_t vcpu, uint8_t vector, hv_apic_intr_trigger_t trig) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_map(void * _Nonnull addr, hv_ipa_t ipa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#else
hv_return_t hv_vm_map(hv_uvaddr_t _Nonnull uva, hv_gpaddr_t gpa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_map_space(hv_vm_space_t asid, hv_uvaddr_t _Nonnull uva, hv_gpaddr_t gpa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_protect(hv_ipa_t ipa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#else
hv_return_t hv_vm_protect(hv_gpaddr_t gpa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_protect_space(hv_vm_space_t asid, hv_gpaddr_t gpa, size_t size, hv_memory_flags_t flags) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_remove_pio_notifier(uint16_t addr, size_t size, uint32_t value, mach_port_t mach_port, hv_ion_flags_t flags) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_send_ioapic_intr(uint64_t data) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_set_apic_bus_freq(uint64_t freq) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_space_create(hv_vm_space_t * _Nonnull asid) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_space_destroy(hv_vm_space_t asid) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_sync_tsc(uint64_t tsc) { Stop(__func__); }
#endif
#ifndef __x86_64__
hv_return_t hv_vm_unmap(hv_ipa_t ipa, size_t size) { Stop(__func__); }
#else
hv_return_t hv_vm_unmap(hv_gpaddr_t gpa, size_t size) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vm_unmap_space(hv_vm_space_t asid, hv_gpaddr_t gpa, size_t size) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_get_msr_info(hv_vmx_msr_info_t field, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_read_capability(hv_vmx_capability_t field, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_get_cap_write_vmcs(hv_vcpuid_t vcpu, uint32_t field, uint64_t * _Nonnull allowed_0, uint64_t * _Nonnull allowed_1) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_read_shadow_vmcs(hv_vcpuid_t vcpu, uint32_t field, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_read_vmcs(hv_vcpuid_t vcpu, uint32_t field, uint64_t * _Nonnull value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_set_apic_address(hv_vcpuid_t vcpu, hv_gpaddr_t gpa) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_set_apic_address_space(hv_vcpuid_t vcpu, hv_vm_space_t asid, hv_gpaddr_t gpa) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_set_shadow_access(hv_vcpuid_t vcpu, uint32_t field, hv_shadow_flags_t flags) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_write_shadow_vmcs(hv_vcpuid_t vcpu, uint32_t field, uint64_t value) { Stop(__func__); }
#endif
#ifdef __x86_64__
hv_return_t hv_vmx_vcpu_write_vmcs(hv_vcpuid_t vcpu, uint32_t field, uint64_t value) { Stop(__func__); }
#endif
