#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <os/availability.h>
#if TARGET_OS_IPHONE
#include <OpenGLES/gltypes.h>
#include <OpenGLES/OpenGLESAvailability.h>
#else
#include <OpenGL/gltypes.h>
#include <OpenGL/OpenGLAvailability.h>
#endif
