#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INTicketedEventCategory : NSInteger;
typedef enum INTicketedEventCategory INTicketedEventCategory;

enum API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos) INTicketedEventCategory : NSInteger {
    INTicketedEventCategoryUnknown = 0,
    INTicketedEventCategoryMovie
};

#ifdef __cplusplus
}
#endif
