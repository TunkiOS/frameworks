// The threading model asked of BLAS and LAPACK. Nothing here runs on more than one thread yet, so the model is
// only kept and given back.

#include <vecLib/thread_api.h>
#include <stdatomic.h>

static _Atomic unsigned int model = BLAS_THREADING_MULTI_THREADED;

__attribute__((visibility("default")))
int BLASSetThreading(const enum BLAS_THREADING threading) {
    if (threading >= BLAS_THREADING_MAX_OPTIONS) return -1;
    atomic_store(&model, threading);
    return 0;
}

__attribute__((visibility("default")))
enum BLAS_THREADING BLASGetThreading(void) { return (enum BLAS_THREADING)atomic_load(&model); }
