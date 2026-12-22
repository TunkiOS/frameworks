#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <BrowserEngineCore/BEMacros.h>
#include <TargetConditionals.h>
#include <os/base.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(__OBJC__) && !defined(__x86_64__)

API_AVAILABLE(macos(14.3), ios(17.4)) API_UNAVAILABLE(tvos, watchos, macCatalyst) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) __attribute__((optnone)) __attribute__((noinline)) __attribute__((direct_call_only)) __attribute__((visibility("default"))) extern void be_memory_inline_jit_restrict_rwx_to_rw_with_witness_impl(void);
#endif
#ifndef __x86_64__
API_AVAILABLE(macos(14.3), ios(17.4)) API_UNAVAILABLE(tvos, watchos, macCatalyst) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) __attribute__((optnone)) __attribute__((noinline)) __attribute__((direct_call_only)) __attribute__((visibility("default"))) extern void be_memory_inline_jit_restrict_rwx_to_rx_with_witness_impl(void);
API_AVAILABLE(macos(14.3), ios(17.4)) API_UNAVAILABLE(tvos, watchos, macCatalyst) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) __attribute__((noinline)) __attribute__((visibility("default"))) extern int be_memory_inline_jit_restrict_with_witness_supported(void);

#define BE_JIT_WRITE_PROTECT_TAG 0x4a4954l
#define _BE_INST_PACIBZ ".int 0xd503235f"
#define _BE_INST_PACIB_X0_X1 ".int 0xdac10420"
#endif

#ifdef __cplusplus
}
#endif
