#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INConditionalOperator : NSInteger;
typedef enum INConditionalOperator INConditionalOperator;

/// How many of several things have to be so.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INConditionalOperator : NSInteger {
    /// All.
    INConditionalOperatorAll = 0,
    /// Any.
    INConditionalOperatorAny,
    /// None of them.
    INConditionalOperatorNone
};

#ifdef __cplusplus
}
#endif
