/* Inline functions of <os/trace.h>. */
#ifndef _SYSROOT_INLINES_OS_TRACE_H_
#define _SYSROOT_INLINES_OS_TRACE_H_

/* Whether trace messages of a type are recorded now. Only the info and debug
   types can be off. */
API_DEPRECATED_WITH_REPLACEMENT("os_log_type_enabled", macos(10.10, 10.13), ios(8.0, 11.0), watchos(2.0, 4.0), tvos(8.0, 11.0))
OS_NOTHROW OS_WARN_RESULT OS_ALWAYS_INLINE
static inline bool
os_trace_type_enabled(uint8_t type)
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (type == OS_TRACE_TYPE_INFO)
        return os_trace_info_enabled();
    if (type == OS_TRACE_TYPE_DEBUG)
        return os_trace_debug_enabled();
    return true;
#pragma clang diagnostic pop
}

#endif
