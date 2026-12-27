#pragma once
#include <os/availability.h>
// ARKitCore, a framework below this one, declares these. This repository
// doesn't have it, so without an SDK there is nothing to declare.
#if __has_include(<ARKitCore/room_tracking.h>)
#include <ARKitCore/room_tracking.h>
#endif
