#pragma once
#include <os/availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum BLAS_THREADING : unsigned int {
    BLAS_THREADING_MULTI_THREADED API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) = 0,
    BLAS_THREADING_SINGLE_THREADED API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)),
    BLAS_THREADING_MAX_OPTIONS API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0))
};
int BLASSetThreading(const enum BLAS_THREADING threading) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
enum BLAS_THREADING BLASGetThreading() API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

#ifdef __cplusplus
}
#endif
