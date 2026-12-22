#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain EPErrorDomain API_AVAILABLE(macos(10.15));
enum EPError : NSInteger;
typedef enum EPError EPError;

enum __attribute__((ns_error_domain(EPErrorDomain))) API_AVAILABLE(macos(10.15)) EPError : NSInteger {
    EPErrorGeneric = 1,
    EPErrorNotADeveloperTool
};

#ifdef __cplusplus
}
#endif
