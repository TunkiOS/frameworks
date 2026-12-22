#pragma once
#include <os/availability.h>

#define __OPENDIRECTORY_CFOPENDIRECTORY__ 1

#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __ODContext;
typedef const struct __ODContext *ODContextRef;
struct __ODNode;
typedef struct __ODNode *ODNodeRef;
struct __ODQuery;
typedef struct __ODQuery *ODQueryRef;
struct __ODRecord;
typedef struct __ODRecord *ODRecordRef;
struct __ODSession;
typedef struct __ODSession *ODSessionRef;
extern const CFStringRef kODErrorDomainFramework API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif

#include <CFOpenDirectory/CFOpenDirectoryConstants.h>
#include <CFOpenDirectory/CFODContext.h>
#include <CFOpenDirectory/CFODNode.h>
#include <CFOpenDirectory/CFODQuery.h>
#include <CFOpenDirectory/CFODRecord.h>
#include <CFOpenDirectory/CFODSession.h>
