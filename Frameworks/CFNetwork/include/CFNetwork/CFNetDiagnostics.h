#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFNetDiagnostic;
typedef struct __CFNetDiagnostic *CFNetDiagnosticRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetDiagnosticStatusValues : int;
typedef enum CFNetDiagnosticStatusValues CFNetDiagnosticStatusValues;

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) CFNetDiagnosticStatusValues : int {
    kCFNetDiagnosticNoErr = 0,
    kCFNetDiagnosticErr = -66560L,
    kCFNetDiagnosticConnectionUp = -66559L,
    kCFNetDiagnosticConnectionIndeterminate = -66558L,
    kCFNetDiagnosticConnectionDown = -66557L
};
#else
typedef int CFNetDiagnosticStatusValues;

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) {
    kCFNetDiagnosticNoErr = 0,
    kCFNetDiagnosticErr = -66560L,
    kCFNetDiagnosticConnectionUp = -66559L,
    kCFNetDiagnosticConnectionIndeterminate = -66558L,
    kCFNetDiagnosticConnectionDown = -66557L
};
#endif
typedef CFIndex CFNetDiagnosticStatus API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
__attribute__((visibility("default"))) extern CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithStreams(CFAllocatorRef _Nullable alloc, CFReadStreamRef _Nullable readStream, CFWriteStreamRef _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
__attribute__((visibility("default"))) extern CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithURL(CFAllocatorRef _Nonnull alloc, CFURLRef _Nonnull url) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
__attribute__((visibility("default"))) extern void CFNetDiagnosticSetName(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nonnull name) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
__attribute__((visibility("default"))) extern CFNetDiagnosticStatus CFNetDiagnosticDiagnoseProblemInteractively(CFNetDiagnosticRef _Nonnull details) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
__attribute__((visibility("default"))) extern CFNetDiagnosticStatus CFNetDiagnosticCopyNetworkStatusPassively(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nullable * _Nullable description) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));

#ifdef __cplusplus
}
#endif
