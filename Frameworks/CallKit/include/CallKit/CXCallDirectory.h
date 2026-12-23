#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

/// A phone number as digits, with the code of the country in front.
typedef int64_t CXCallDirectoryPhoneNumber;

#ifdef __cplusplus
extern "C" {
#endif

/// The highest phone number there can be.
static const CXCallDirectoryPhoneNumber CXCallDirectoryPhoneNumberMax = (9223372036854775807LL - 1);

#ifdef __cplusplus
}
#endif
