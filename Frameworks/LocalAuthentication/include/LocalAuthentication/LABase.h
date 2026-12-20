#pragma once

/// Marks a declaration as part of the framework's exported interface.
#ifndef LA_EXPORT
    #define LA_EXPORT __attribute__((visibility("default")))
#endif

/// Marks an external C declaration as exported, using C linkage under C++.
#ifndef LA_EXTERN
    #ifdef __cplusplus
        #define LA_EXTERN extern "C" __attribute__((visibility("default")))
    #else
        #define LA_EXTERN extern __attribute__((visibility("default")))
    #endif
#endif
