#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <ConditionalMacros.h>
#include <sys/types.h>
#include <stdint.h>

typedef int64_t sint64;
typedef uint64_t uint64;
typedef int32_t sint32;
typedef int16_t sint16;
typedef int8_t sint8;
typedef uint32_t uint32;
typedef uint16_t uint16;
typedef uint8_t uint8;
typedef intptr_t CSSM_INTPTR;
typedef size_t CSSM_SIZE;
#endif
