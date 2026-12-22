#pragma once
#include <os/availability.h>

#define __LSCONSTANTS__ 1

#include <MacTypes.h>
#include <Availability.h>
#include <CoreFoundation/CFAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kLSNo32BitEnvironmentErr = -10386,
    kLSMalformedLocErr = -10400,
    kLSAppInTrashErr = -10660,
    kLSExecutableIncorrectFormat = -10661,
    kLSAttributeNotFoundErr = -10662,
    kLSAttributeNotSettableErr = -10663,
    kLSIncompatibleApplicationVersionErr = -10664,
    kLSNoRosettaEnvironmentErr = -10665,
    kLSGarbageCollectionUnsupportedErr = -10666,
    kLSUnknownErr = -10810,
    kLSNotAnApplicationErr = -10811,
    kLSNotInitializedErr = -10812,
    kLSDataUnavailableErr = -10813,
    kLSApplicationNotFoundErr = -10814,
    kLSUnknownTypeErr = -10815,
    kLSDataTooOldErr = -10816,
    kLSDataErr = -10817,
    kLSLaunchInProgressErr = -10818,
    kLSNotRegisteredErr = -10819,
    kLSAppDoesNotClaimTypeErr = -10820,
    kLSAppDoesNotSupportSchemeWarning = -10821,
    kLSServerCommunicationErr = -10822,
    kLSCannotSetInfoErr = -10823,
    kLSNoRegistrationInfoErr = -10824,
    kLSIncompatibleSystemVersionErr = -10825,
    kLSNoLaunchPermissionErr = -10826,
    kLSNoExecutableErr = -10827,
    kLSNoClassicEnvironmentErr = -10828,
    kLSMultipleSessionsNotSupportedErr = -10829
};
#else

enum {
    kLSNo32BitEnvironmentErr = -10386,
    kLSMalformedLocErr = -10400,
    kLSAppInTrashErr = -10660,
    kLSExecutableIncorrectFormat = -10661,
    kLSAttributeNotFoundErr = -10662,
    kLSAttributeNotSettableErr = -10663,
    kLSIncompatibleApplicationVersionErr = -10664,
    kLSNoRosettaEnvironmentErr = -10665,
    kLSGarbageCollectionUnsupportedErr = -10666,
    kLSUnknownErr = -10810,
    kLSNotAnApplicationErr = -10811,
    kLSNotInitializedErr = -10812,
    kLSDataUnavailableErr = -10813,
    kLSApplicationNotFoundErr = -10814,
    kLSUnknownTypeErr = -10815,
    kLSDataTooOldErr = -10816,
    kLSDataErr = -10817,
    kLSLaunchInProgressErr = -10818,
    kLSNotRegisteredErr = -10819,
    kLSAppDoesNotClaimTypeErr = -10820,
    kLSAppDoesNotSupportSchemeWarning = -10821,
    kLSServerCommunicationErr = -10822,
    kLSCannotSetInfoErr = -10823,
    kLSNoRegistrationInfoErr = -10824,
    kLSIncompatibleSystemVersionErr = -10825,
    kLSNoLaunchPermissionErr = -10826,
    kLSNoExecutableErr = -10827,
    kLSNoClassicEnvironmentErr = -10828,
    kLSMultipleSessionsNotSupportedErr = -10829
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) LSRolesMask : OptionBits;
typedef enum LSRolesMask LSRolesMask;

enum LSRolesMask : OptionBits {
    kLSRolesNone = 1,
    kLSRolesViewer = 2,
    kLSRolesEditor = 4,
    kLSRolesShell = 8,
    kLSRolesAll = (UInt32)4294967295U
};
#else
typedef OptionBits LSRolesMask;

enum {
    kLSRolesNone = 1,
    kLSRolesViewer = 2,
    kLSRolesEditor = 4,
    kLSRolesShell = 8,
    kLSRolesAll = (UInt32)4294967295U
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kLSUnknownType = 0,
    kLSUnknownCreator = 0
};
#else

enum {
    kLSUnknownType = 0,
    kLSUnknownCreator = 0
};
#endif

#ifdef __cplusplus
}
#endif
