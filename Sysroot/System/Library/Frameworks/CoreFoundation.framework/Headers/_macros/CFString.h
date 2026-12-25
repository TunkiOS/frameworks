/* Function-like macros of <CoreFoundation/CFString.h>. */
#ifndef _SYSROOT_MACROS_COREFOUNDATION_CFSTRING_H_
#define _SYSROOT_MACROS_COREFOUNDATION_CFSTRING_H_

/* A constant string object from a literal, made by the compiler. */
#define CFSTR(cStr) ((CFStringRef)__builtin___CFStringMakeConstantString("" cStr ""))

/* Parameter F is a format for the arguments from A on (0 for a va_list);
   and parameter A is a format the result is one for too. */
#define CF_FORMAT_FUNCTION(F, A) __attribute__((format(CFString, F, A)))
#define CF_FORMAT_ARGUMENT(A) __attribute__((format_arg(A)))

#endif
