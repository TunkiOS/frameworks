#pragma once
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __swift__
/// What Swift's names for the settings are in. It has no values of its own.
typedef struct AccessibilitySettings { void *_reserved; } AccessibilitySettings;
#endif
