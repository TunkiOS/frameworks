/* The level of checking for <secure/_common.h>, which the generated header
 * has as it is by default: 2. */
#ifndef _SYSROOT_INLINES_SECURE__COMMON_H_
#define _SYSROOT_INLINES_SECURE__COMMON_H_

/* _FORTIFY_SOURCE chooses another. There is none in C++, where a macro would
 * take the place of a qualified name, nor under AddressSanitizer, which does
 * its own. */
#if defined(__cplusplus) || __has_feature(address_sanitizer) \
    || (defined(_FORTIFY_SOURCE) && _FORTIFY_SOURCE < 1)
#undef _USE_FORTIFY_LEVEL
#define _USE_FORTIFY_LEVEL 0
#elif defined(_FORTIFY_SOURCE) && _FORTIFY_SOURCE == 1
#undef _USE_FORTIFY_LEVEL
#define _USE_FORTIFY_LEVEL 1
#endif

#endif
