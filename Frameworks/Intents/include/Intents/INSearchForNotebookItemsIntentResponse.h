#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INSortType.h>

@class INNote;
@class INTask;
@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForNotebookItemsIntentResponseCode : NSInteger;
typedef enum INSearchForNotebookItemsIntentResponseCode INSearchForNotebookItemsIntentResponseCode;

enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSearchForNotebookItemsIntentResponseCode : NSInteger {
    INSearchForNotebookItemsIntentResponseCodeUnspecified = 0,
    INSearchForNotebookItemsIntentResponseCodeReady,
    INSearchForNotebookItemsIntentResponseCodeInProgress,
    INSearchForNotebookItemsIntentResponseCodeSuccess,
    INSearchForNotebookItemsIntentResponseCodeFailure,
    INSearchForNotebookItemsIntentResponseCodeFailureRequiringAppLaunch
};

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForNotebookItemsIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INSearchForNotebookItemsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INSearchForNotebookItemsIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INNote *> *notes;
@property (readwrite, copy, atomic, nullable) NSArray<INTaskList *> *taskLists;
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *tasks;
@property (assign, readwrite, atomic) INSortType sortType;
@end

#ifdef __cplusplus
}
#endif
