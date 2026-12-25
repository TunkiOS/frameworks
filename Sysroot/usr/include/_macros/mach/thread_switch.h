/* Function-like macro of <mach/thread_switch.h>. */
#ifndef _SYSROOT_MACROS_MACH_THREAD_SWITCH_H_
#define _SYSROOT_MACROS_MACH_THREAD_SWITCH_H_

/* Whether a value is in the range kept for thread_switch's options. Three
 * are declared; the range goes on to 5. */
#define valid_switch_option(opt) ((opt) >= SWITCH_OPTION_NONE && (opt) <= 5)

#endif
