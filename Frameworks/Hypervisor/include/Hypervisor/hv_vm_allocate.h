#pragma once
#include <os/availability.h>
#include <Hypervisor/hv_base.h>
#include <os/availability.h>
#include <os/base.h>
#include <sys/types.h>
#ifndef __x86_64__
#include <Hypervisor/hv_vm_types.h>
#include <arm64/hv/hv_kern_types.h>
#else
#include <Hypervisor/hv_error.h>
#include <Hypervisor/hv_types.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

enum {
    HV_ALLOCATE_DEFAULT = 0
};
typedef uint64_t hv_allocate_flags_t;
#ifndef __x86_64__
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.1)) extern hv_return_t hv_vm_allocate(void * _Nullable * _Nonnull uvap, size_t size, hv_allocate_flags_t flags);
#else
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0)) extern hv_return_t hv_vm_allocate(void * _Nullable * _Nonnull uvap, size_t size, hv_allocate_flags_t flags);
#endif
#ifndef __x86_64__
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.1)) extern hv_return_t hv_vm_deallocate(void * _Nonnull uva, size_t size);
#else
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0)) extern hv_return_t hv_vm_deallocate(void * _Nonnull uva, size_t size);
#endif

#ifdef __cplusplus
}
#endif
