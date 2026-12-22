#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ILMessageFilterAction : NSInteger;
typedef enum ILMessageFilterAction ILMessageFilterAction;

enum API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos) ILMessageFilterAction : NSInteger {
    ILMessageFilterActionNone = 0,
    ILMessageFilterActionAllow = 1,
    ILMessageFilterActionJunk = 2,
    ILMessageFilterActionFilter API_DEPRECATED("No longer supported.", ios(11.0, 14.0), macCatalyst(13.0, 14.0)) API_UNAVAILABLE(macos, watchos) = ILMessageFilterActionJunk,
    ILMessageFilterActionPromotion API_AVAILABLE(ios(14.0), macCatalyst(14.0)) API_UNAVAILABLE(tvos, macos, watchos) = 3,
    ILMessageFilterActionTransaction API_AVAILABLE(ios(14.0), macCatalyst(14.0)) API_UNAVAILABLE(tvos, macos, watchos) = 4
};
enum __attribute__((enum_extensibility(open))) ILMessageFilterSubAction : NSInteger;
typedef enum ILMessageFilterSubAction ILMessageFilterSubAction;

enum API_AVAILABLE(ios(16.0), macCatalyst(16.0)) API_UNAVAILABLE(tvos, macos, watchos) ILMessageFilterSubAction : NSInteger {
    ILMessageFilterSubActionNone = 0,
    ILMessageFilterSubActionTransactionalOthers = 10000,
    ILMessageFilterSubActionTransactionalFinance = 10001,
    ILMessageFilterSubActionTransactionalOrders = 10002,
    ILMessageFilterSubActionTransactionalReminders = 10003,
    ILMessageFilterSubActionTransactionalHealth = 10004,
    ILMessageFilterSubActionTransactionalWeather = 10005,
    ILMessageFilterSubActionTransactionalCarrier = 10006,
    ILMessageFilterSubActionTransactionalRewards = 10007,
    ILMessageFilterSubActionTransactionalPublicServices = 10008,
    ILMessageFilterSubActionPromotionalOthers = 20000,
    ILMessageFilterSubActionPromotionalOffers = 20001,
    ILMessageFilterSubActionPromotionalCoupons = 20002
};

#ifdef __cplusplus
}
#endif
