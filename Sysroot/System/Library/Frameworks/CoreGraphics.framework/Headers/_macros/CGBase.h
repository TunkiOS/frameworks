/* Function-like macros of <CoreGraphics/CGBase.h>. */
#ifndef _SYSROOT_MACROS_COREGRAPHICS_CGBASE_H_
#define _SYSROOT_MACROS_COREGRAPHICS_CGBASE_H_

/* What the compiler has. */
#if defined(__has_attribute)
#define __CG_HAS_COMPILER_ATTRIBUTE(attribute) __has_attribute(attribute)
#else
#define __CG_HAS_COMPILER_ATTRIBUTE(attribute) 0
#endif
#if defined(__has_extension)
#define __CG_HAS_COMPILER_EXTENSION(extension) __has_extension(extension)
#else
#define __CG_HAS_COMPILER_EXTENSION(extension) 0
#endif

/* Deprecated, with an explanation. */
#define __CG_DEPRECATED_WITH_MSG(msg) __attribute__((deprecated(msg)))
#define __CG_DEPRECATED_ENUMERATOR_WITH_MSG(msg) __CG_DEPRECATED_WITH_MSG(msg)

/* A printf-style function: which parameter is the format, and where its
   arguments start. */
#define __CG_FORMAT_PRINTF(FORMAT_STRING, STARTING_ARG) __attribute__((format(printf, FORMAT_STRING, STARTING_ARG)))
#define __CG_FORMAT_VPRINTF(FORMAT_STRING) __CG_FORMAT_PRINTF(FORMAT_STRING, 0)

#endif
