#ifndef COREIMAGEDEFINES_H
#define COREIMAGEDEFINES_H

#include <TargetConditionals.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>
#include <CoreGraphics/CoreGraphics.h>
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
#define CI_EXTERN_C_BEGIN extern "C" {
#define CI_EXTERN_C_END }
#define CORE_IMAGE_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define CI_EXTERN_C_BEGIN
#define CI_EXTERN_C_END
#define CORE_IMAGE_EXPORT extern __attribute__((visibility("default")))
#endif

/// Marks a class as exported from the framework.
#define CORE_IMAGE_CLASS_EXPORT __attribute__((visibility("default")))

#endif
