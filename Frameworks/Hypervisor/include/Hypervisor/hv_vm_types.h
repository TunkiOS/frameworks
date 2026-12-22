#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#include <Hypervisor/hv_base.h>
#include <arm64/hv/hv_kern_types.h>
#include <os/object.h>
#endif
#if defined(__OBJC__) && !defined(__x86_64__)

@protocol OS_hv_vm_config <NSObject>
@end

typedef NSObject<OS_hv_vm_config> *hv_vm_config_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#if !defined(__OBJC__) && !defined(__x86_64__)
struct hv_vm_config_s;
typedef struct hv_vm_config_s *hv_vm_config_t;
#endif
#ifndef __x86_64__
typedef uint64_t hv_ipa_t;
typedef uint64_t hv_memory_flags_t;
#endif

#ifdef __cplusplus
}
#endif
