#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFNetDiagnostic;
/// A connection or a URL that is to be examined for problems.
typedef struct __CFNetDiagnostic *CFNetDiagnosticRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetDiagnosticStatusValues : int;
/// What an examination found.
typedef enum CFNetDiagnosticStatusValues CFNetDiagnosticStatusValues;

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) CFNetDiagnosticStatusValues : int {
    /// There is no problem.
    kCFNetDiagnosticNoErr = 0,
    /// The examination failed.
    kCFNetDiagnosticErr = -66560L,
    /// The connection seems to work.
    kCFNetDiagnosticConnectionUp = -66559L,
    /// It isn't known whether the connection works.
    kCFNetDiagnosticConnectionIndeterminate = -66558L,
    /// The connection doesn't work.
    kCFNetDiagnosticConnectionDown = -66557L
};
#else
typedef int CFNetDiagnosticStatusValues;

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) {
    /// There is no problem.
    kCFNetDiagnosticNoErr = 0,
    /// The examination failed.
    kCFNetDiagnosticErr = -66560L,
    /// The connection seems to work.
    kCFNetDiagnosticConnectionUp = -66559L,
    /// It isn't known whether the connection works.
    kCFNetDiagnosticConnectionIndeterminate = -66558L,
    /// The connection doesn't work.
    kCFNetDiagnosticConnectionDown = -66557L
};
#endif
/// One of CFNetDiagnosticStatusValues.
typedef CFIndex CFNetDiagnosticStatus API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// Makes an object to examine the connection of one or two streams.
__attribute__((visibility("default"))) extern CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithStreams(CFAllocatorRef _Nullable alloc, CFReadStreamRef _Nullable readStream, CFWriteStreamRef _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// Makes an object to examine the way to a URL.
__attribute__((visibility("default"))) extern CFNetDiagnosticRef _Nonnull CFNetDiagnosticCreateWithURL(CFAllocatorRef _Nonnull alloc, CFURLRef _Nonnull url) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// Sets the name that the user sees instead of the URL's or the host's.
__attribute__((visibility("default"))) extern void CFNetDiagnosticSetName(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nonnull name) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// Opens an assistant that helps the user. There is none here, so that it fails.
__attribute__((visibility("default"))) extern CFNetDiagnosticStatus CFNetDiagnosticDiagnoseProblemInteractively(CFNetDiagnosticRef _Nonnull details) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));
/// Tells what is known without sending anything, also in words for the user.
__attribute__((visibility("default"))) extern CFNetDiagnosticStatus CFNetDiagnosticCopyNetworkStatusPassively(CFNetDiagnosticRef _Nonnull details, CFStringRef _Nullable * _Nullable description) API_DEPRECATED("No longer supported.", macos(10.4, 10.13));

#ifdef __cplusplus
}
#endif
