#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFAvailability.h>
#include <os/availability.h>
#include <stdint.h>
#include <TargetConditionals.h>

// What is never null. Swift is not told, and sees these as implicitly unwrapped, as it does with macOS's SDK.
#ifdef __swift__
#define COLORSYNC_NONNULL
#else
#define COLORSYNC_NONNULL _Nonnull
#endif
