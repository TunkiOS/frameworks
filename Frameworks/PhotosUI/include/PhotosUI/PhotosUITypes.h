#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *PHProjectType __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

extern const PHProjectType PHProjectTypeUndefined API_AVAILABLE(macos(10.13));
typedef NSString *PHProjectCategory __attribute__((swift_wrapper(enum)));
extern const PHProjectCategory PHProjectCategoryBook API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryCalendar API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryCard API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryPrints API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategorySlideshow API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryWallDecor API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryOther API_AVAILABLE(macos(10.14));
extern const PHProjectCategory PHProjectCategoryUndefined API_AVAILABLE(macos(10.14.2));

#ifdef __cplusplus
}
#endif
