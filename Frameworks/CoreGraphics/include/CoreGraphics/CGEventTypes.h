#pragma once
#include <CoreFoundation/CFBase.h>

/// A low-level input event: a key press, a mouse movement or a scroll, say.
typedef struct CF_BRIDGED_TYPE(id) __CGEvent *CGEventRef;
