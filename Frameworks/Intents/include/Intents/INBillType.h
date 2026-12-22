#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INBillType : NSInteger;
typedef enum INBillType INBillType;

/// The kinds of bills.
enum API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INBillType : NSInteger {
    /// It isn't known.
    INBillTypeUnknown = 0,
    /// Auto insurance.
    INBillTypeAutoInsurance,
    /// Cable.
    INBillTypeCable,
    /// Car lease.
    INBillTypeCarLease,
    /// Car loan.
    INBillTypeCarLoan,
    /// Credit card.
    INBillTypeCreditCard,
    /// Electricity.
    INBillTypeElectricity,
    /// Gas.
    INBillTypeGas,
    /// Garbage and recycling.
    INBillTypeGarbageAndRecycling,
    /// Health insurance.
    INBillTypeHealthInsurance,
    /// Home insurance.
    INBillTypeHomeInsurance,
    /// Internet.
    INBillTypeInternet,
    /// Life insurance.
    INBillTypeLifeInsurance,
    /// Mortgage.
    INBillTypeMortgage,
    /// Music streaming.
    INBillTypeMusicStreaming,
    /// Phone.
    INBillTypePhone,
    /// Rent.
    INBillTypeRent,
    /// Sewer.
    INBillTypeSewer,
    /// Student loan.
    INBillTypeStudentLoan,
    /// Traffic ticket.
    INBillTypeTrafficTicket,
    /// Tuition.
    INBillTypeTuition,
    /// Utilities.
    INBillTypeUtilities,
    /// Water.
    INBillTypeWater
};

#ifdef __cplusplus
}
#endif
