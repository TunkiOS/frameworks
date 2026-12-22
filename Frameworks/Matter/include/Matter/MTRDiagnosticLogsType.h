#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTRDiagnosticLogType : NSInteger;
typedef enum MTRDiagnosticLogType MTRDiagnosticLogType;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) MTRDiagnosticLogType : NSInteger {
    MTRDiagnosticLogTypeEndUserSupport = 0,
    MTRDiagnosticLogTypeNetworkDiagnostics = 1,
    MTRDiagnosticLogTypeCrash = 2
};

#ifdef __cplusplus
}
#endif
