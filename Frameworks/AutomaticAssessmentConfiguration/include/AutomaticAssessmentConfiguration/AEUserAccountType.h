#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(closed))) AEUserAccountType : NSInteger;
typedef enum AEUserAccountType AEUserAccountType;

enum __attribute__((swift_name("AEUserAccountType"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) AEUserAccountType : NSInteger {
    AEUserAccountTypeAny = 0,
    AEUserAccountTypeStandard = 1,
    AEUserAccountTypeGuest = 2
};

#ifdef __cplusplus
}
#endif
