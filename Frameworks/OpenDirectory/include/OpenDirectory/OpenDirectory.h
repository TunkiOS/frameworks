#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif
#include <CFOpenDirectory/CFOpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The domain of this framework's errors.
extern NSString *const ODFrameworkErrorDomain API_AVAILABLE(macos(10.6));
#endif

#ifdef __cplusplus
}
#endif

#ifdef __OBJC__

#include <OpenDirectory/ODSession.h>
#include <OpenDirectory/ODRecord.h>
#include <OpenDirectory/ODNode.h>
#include <OpenDirectory/ODQuery.h>
#include <OpenDirectory/ODConfiguration.h>
#include <OpenDirectory/ODMappings.h>
#include <OpenDirectory/ODRecordMap.h>
#include <OpenDirectory/ODAttributeMap.h>
#include <OpenDirectory/ODModuleEntry.h>
#include <OpenDirectory/ODContext.h>
#endif
