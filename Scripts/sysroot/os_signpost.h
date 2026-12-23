/*
 * <os/signpost.h> for a sysroot without it (Scripts/darwin-sysroot.sh
 * installs it there). It declares what Swift's os overlay and Foundation
 * take from the module os.signpost: the identifier and type of a signpost
 * and the four functions macOS's libsystem_trace exports, with the names,
 * types and availability of the macOS SDK's declarations; Scripts/sysroot/
 * exports adds the functions to the sysroot's stub of that library. The C macros that emit signposts are left out: Swift
 * does not import them, and the overlay writes its buffers itself.
 */
#ifndef _OS_SIGNPOST_SYSROOT_H
#define _OS_SIGNPOST_SYSROOT_H

#include <os/log.h>
#include <stdbool.h>
#include <stdint.h>

#ifdef API_AVAILABLE
#define _OS_SIGNPOST_SINCE_2018 API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0))
#else
#define _OS_SIGNPOST_SINCE_2018
#endif

#ifdef __cplusplus
extern "C" {
#endif

#pragma clang assume_nonnull begin

/* Pairs a signpost interval's beginning with its end. */
typedef uint64_t os_signpost_id_t;

/* No identifier (signposts are off), a handle that cannot make one, and the
 * one for intervals of a name that never overlap. */
#define OS_SIGNPOST_ID_NULL ((os_signpost_id_t)0)
#define OS_SIGNPOST_ID_INVALID (~(os_signpost_id_t)0)
#define OS_SIGNPOST_ID_EXCLUSIVE ((os_signpost_id_t)0xEEEEB0B5B2B2EEEEull)

/* What a signpost marks: a moment, or the beginning or end of an interval.
 * Declared as the C library's other os enumerations are, so that Swift sees
 * a struct over its raw value. */
#ifdef OS_ENUM
OS_ENUM(os_signpost_type, uint8_t,
    OS_SIGNPOST_EVENT = 0,
    OS_SIGNPOST_INTERVAL_BEGIN = 1,
    OS_SIGNPOST_INTERVAL_END = 2,
);
#else
typedef enum : uint8_t {
    OS_SIGNPOST_EVENT = 0,
    OS_SIGNPOST_INTERVAL_BEGIN = 1,
    OS_SIGNPOST_INTERVAL_END = 2,
} os_signpost_type_t;
#endif

/* An identifier made from a pointer, for intervals that follow one object. */
_OS_SIGNPOST_SINCE_2018
extern os_signpost_id_t os_signpost_id_make_with_pointer(os_log_t log, const void *_Nullable ptr);

/* A new identifier, for signposts sent to the handle. */
_OS_SIGNPOST_SINCE_2018
extern os_signpost_id_t os_signpost_id_generate(os_log_t log) __attribute__((__warn_unused_result__));

/* Whether signposts sent to the handle are recorded. */
_OS_SIGNPOST_SINCE_2018
extern bool os_signpost_enabled(os_log_t log) __attribute__((__warn_unused_result__));

/* Records a signpost whose format's arguments are already encoded in buf. */
_OS_SIGNPOST_SINCE_2018
extern void _os_signpost_emit_with_name_impl(void *dso, os_log_t log, os_signpost_type_t type, os_signpost_id_t spid,
                                             const char *name, const char *format, uint8_t *buf, uint32_t size);

#pragma clang assume_nonnull end

#ifdef __cplusplus
}
#endif

#endif
