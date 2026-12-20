#pragma once
#import <Foundation/Foundation.h>

/// Visibility for public background task declarations.
#ifdef __cplusplus
#define BG_EXTERN extern "C" __attribute__((visibility("default")))
#else
#define BG_EXTERN extern __attribute__((visibility("default")))
#endif
