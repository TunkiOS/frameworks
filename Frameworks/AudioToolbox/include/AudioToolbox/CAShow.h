#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreFoundation/CFBase.h>
#include <os/base.h>
#include <stdio.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Prints something about an object of this framework.
__attribute__((visibility("default"))) extern void CAShow(void * _Nonnull inObject) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Prints something about an object of this framework into a file.
__attribute__((visibility("default"))) extern void CAShowFile(void * _Nonnull inObject, FILE * _Nonnull inFile) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
