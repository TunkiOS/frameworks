#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __x86_64__

enum API_UNAVAILABLE(ios) {
    JRSSecurityExecutableCodeSignatureMissing API_UNAVAILABLE(ios) = 0,
    JRSSecurityExecutableCodeSignatureUnverifiable API_UNAVAILABLE(ios) = 1,
    JRSSecurityExecutableCodeSignatureValidatedThroughTrustedCA API_UNAVAILABLE(ios) = 2,
    JRSSecurityExecutableCodeSignatureExplicitlyTrusted API_UNAVAILABLE(ios) = 3,
    JRSSecurityExecutableCodeSignatureExplicitlyUntrusted API_UNAVAILABLE(ios) = 4,
    JRSSecurityExecutableCodeSignatureExpired API_UNAVAILABLE(ios) = 5
};
typedef uint32_t JRSSecurityExecutableCodeSignatureEvaluation API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    JRSSecurityExecutionPolicyNoPrompt API_UNAVAILABLE(ios) = 0,
    JRSSecurityExecutionPolicyOKPrompt API_UNAVAILABLE(ios) = 1,
    JRSSecurityExecutionPolicyWarnPrompt API_UNAVAILABLE(ios) = 2,
    JRSSecurityExecutionPolicyBlockExecution API_UNAVAILABLE(ios) = 3
};
typedef uint32_t JRSSecurityExecutionPolicy API_UNAVAILABLE(ios);

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface JRSSecurity : NSObject
+ (JRSSecurityExecutionPolicy)executionPolicyForExecutableCodeSignatureEvaluation:(JRSSecurityExecutableCodeSignatureEvaluation)evaluation API_UNAVAILABLE(ios);
@end

#endif

#ifdef __cplusplus
}
#endif
