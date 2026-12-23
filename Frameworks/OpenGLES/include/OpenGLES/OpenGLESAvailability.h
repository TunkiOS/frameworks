#pragma once
#include <os/availability.h>

/// Marks what is deprecated, unless GLES_SILENCE_DEPRECATION is defined.
#ifdef GLES_SILENCE_DEPRECATION
#define OPENGLES_DEPRECATED(...)
#else
#define OPENGLES_DEPRECATED(...) API_DEPRECATED("No longer supported.", __VA_ARGS__)
#endif
