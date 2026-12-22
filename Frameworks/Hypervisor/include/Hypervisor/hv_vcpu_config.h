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

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) __attribute__((warn_unused_result(""))) extern hv_vcpu_config_t _Nonnull hv_vcpu_config_create(void);

typedef enum : uint32_t {
    HV_FEATURE_REG_ID_AA64DFR0_EL1,
    HV_FEATURE_REG_ID_AA64DFR1_EL1,
    HV_FEATURE_REG_ID_AA64ISAR0_EL1,
    HV_FEATURE_REG_ID_AA64ISAR1_EL1,
    HV_FEATURE_REG_ID_AA64MMFR0_EL1,
    HV_FEATURE_REG_ID_AA64MMFR1_EL1,
    HV_FEATURE_REG_ID_AA64MMFR2_EL1,
    HV_FEATURE_REG_ID_AA64PFR0_EL1,
    HV_FEATURE_REG_ID_AA64PFR1_EL1,
    HV_FEATURE_REG_CTR_EL0,
    HV_FEATURE_REG_CLIDR_EL1,
    HV_FEATURE_REG_DCZID_EL0,
    HV_FEATURE_REG_ID_AA64SMFR0_EL1 API_AVAILABLE(macos(15.2)),
    HV_FEATURE_REG_ID_AA64ZFR0_EL1 API_AVAILABLE(macos(15.2)),
    HV_FEATURE_REG_ID_AA64ISAR2_EL1 API_AVAILABLE(macos(27.0)),
    HV_FEATURE_REG_ID_AA64PFR2_EL1 API_AVAILABLE(macos(27.0)),
    HV_FEATURE_REG_ID_AA64MMFR3_EL1 API_AVAILABLE(macos(27.0)),
    HV_FEATURE_REG_ID_AA64MMFR4_EL1 API_AVAILABLE(macos(27.0))
} hv_feature_reg_t;
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_config_get_feature_reg(hv_vcpu_config_t _Nonnull config, hv_feature_reg_t feature_reg, uint64_t * _Nonnull value);
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0)) extern hv_return_t hv_vcpu_config_get_ccsidr_el1_sys_reg_values(hv_vcpu_config_t _Nonnull config, hv_cache_type_t cache_type, uint64_t values[_Nonnull 8]);
#endif

#ifdef __cplusplus
}
#endif
