#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) ILClassificationAction : NSInteger;
typedef enum ILClassificationAction ILClassificationAction;

enum API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos) ILClassificationAction : NSInteger {
    ILClassificationActionNone = 0,
    ILClassificationActionReportNotJunk = 1,
    ILClassificationActionReportJunk = 2,
    ILClassificationActionReportJunkAndBlockSender = 3
};
#else

enum API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos) {
    ILClassificationActionNone = 0,
    ILClassificationActionReportNotJunk = 1,
    ILClassificationActionReportJunk = 2,
    ILClassificationActionReportJunkAndBlockSender = 3
};
#endif

#ifdef __cplusplus
}
#endif
