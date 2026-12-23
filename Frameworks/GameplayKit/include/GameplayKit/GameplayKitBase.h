#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>
#import <Availability.h>
#import <TargetConditionals.h>

/// Tells the compiler that a condition is mostly true.
#define GK_LIKELY(x) __builtin_expect(!!(x), 1)
/// Tells the compiler that a condition is mostly false.
#define GK_UNLIKELY(x) __builtin_expect(!!(x), 0)
