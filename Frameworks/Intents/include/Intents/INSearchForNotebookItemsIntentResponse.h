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

/// What can become of a request to search for notebook items.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INSearchForNotebookItemsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForNotebookItemsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForNotebookItemsIntentResponseCodeReady,
    /// It is being done.
    INSearchForNotebookItemsIntentResponseCodeInProgress,
    /// It was done.
    INSearchForNotebookItemsIntentResponseCodeSuccess,
    /// It failed.
    INSearchForNotebookItemsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForNotebookItemsIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to search for notebook items.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForNotebookItemsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForNotebookItemsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForNotebookItemsIntentResponseCode code;
/// The notes.
@property (readwrite, copy, atomic, nullable) NSArray<INNote *> *notes;
/// The task lists.
@property (readwrite, copy, atomic, nullable) NSArray<INTaskList *> *taskLists;
/// The tasks.
@property (readwrite, copy, atomic, nullable) NSArray<INTask *> *tasks;
/// The sort type.
@property (assign, readwrite, atomic) INSortType sortType;
@end

#ifdef __cplusplus
}
#endif
