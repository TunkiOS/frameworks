/* How hot the machine is: the levels, and the notification that carries one
 * as its state (see notify(3)). */
#ifndef _SYSROOT_LIBKERN_OSTHERMALNOTIFICATION_H
#define _SYSROOT_LIBKERN_OSTHERMALNOTIFICATION_H

#include <sys/cdefs.h>

typedef enum {
    kOSThermalPressureLevelNominal,
    kOSThermalPressureLevelModerate,
    kOSThermalPressureLevelHeavy,
    kOSThermalPressureLevelTrapping,
    kOSThermalPressureLevelSleeping
} OSThermalPressureLevel;

__BEGIN_DECLS

extern const char *const kOSThermalNotificationPressureLevelName;

__END_DECLS

#endif
