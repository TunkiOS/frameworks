#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#define AMAutomatorErrorDomain @"com.apple.Automator"
#define AMActionErrorKey @"AMActionErrorKey"

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) AMErrorCode : NSInteger;
typedef enum AMErrorCode AMErrorCode API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) AMErrorCode : NSInteger {
    AMWorkflowNewerVersionError API_UNAVAILABLE(ios) = -100,
    AMWorkflowPropertyListInvalidError API_UNAVAILABLE(ios) = -101,
    AMWorkflowNewerActionVersionError API_UNAVAILABLE(ios) = -111,
    AMWorkflowOlderActionVersionError API_UNAVAILABLE(ios) = -112,
    AMWorkflowActionsNotLoadedError API_UNAVAILABLE(ios) = -113,
    AMWorkflowNoEnabledActionsError API_UNAVAILABLE(ios) = -114,
    AMUserCanceledError API_UNAVAILABLE(ios) = -128,
    AMNoSuchActionError API_UNAVAILABLE(ios) = -200,
    AMActionNotLoadableError API_UNAVAILABLE(ios) = -201,
    AMActionArchitectureMismatchError API_UNAVAILABLE(ios) = -202,
    AMActionRuntimeMismatchError API_UNAVAILABLE(ios) = -203,
    AMActionLoadError API_UNAVAILABLE(ios) = -204,
    AMActionLinkError API_UNAVAILABLE(ios) = -205,
    AMActionApplicationResourceError API_UNAVAILABLE(ios) = -206,
    AMActionApplicationVersionResourceError API_UNAVAILABLE(ios) = -207,
    AMActionFileResourceError API_UNAVAILABLE(ios) = -208,
    AMActionLicenseResourceError API_UNAVAILABLE(ios) = -209,
    AMActionRequiredActionResourceError API_UNAVAILABLE(ios) = -210,
    AMActionInitializationError API_UNAVAILABLE(ios) = -211,
    AMActionExecutionError API_UNAVAILABLE(ios) = -212,
    AMActionExceptionError API_UNAVAILABLE(ios) = -213,
    AMActionPropertyListInvalidError API_UNAVAILABLE(ios) = -214,
    AMActionInsufficientDataError API_UNAVAILABLE(ios) = -215,
    AMActionIsDeprecatedError API_UNAVAILABLE(ios) = -216,
    AMActionFailedGatekeeperError API_UNAVAILABLE(ios) = -217,
    AMActionSignatureCorruptError API_UNAVAILABLE(ios) = -218,
    AMActionQuarantineError API_UNAVAILABLE(ios) = -219,
    AMActionXProtectError API_UNAVAILABLE(ios) = -220,
    AMActionMalwareError API_UNAVAILABLE(ios) = -221,
    AMActionThirdPartyActionsNotAllowedError API_UNAVAILABLE(ios) = -222,
    AMActionXPCError API_UNAVAILABLE(ios) = -223,
    AMConversionNotPossibleError API_UNAVAILABLE(ios) = -300,
    AMConversionNoDataError API_UNAVAILABLE(ios) = -301,
    AMConversionFailedError API_UNAVAILABLE(ios) = -302
};

#ifdef __cplusplus
}
#endif
