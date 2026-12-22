#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INDateSearchType.h>
#import <Intents/INLocationSearchType.h>
#import <Intents/INNotebookItemType.h>
#import <Intents/INTaskPriority.h>
#import <Intents/INTaskStatus.h>
#import <Intents/INTemporalEventTriggerTypeOptions.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INDateSearchTypeResolutionResult;
@class INLocationSearchTypeResolutionResult;
@class INNotebookItemTypeResolutionResult;
@class INPlacemarkResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INStringResolutionResult;
@class INTaskPriorityResolutionResult;
@class INTaskStatusResolutionResult;
@class INTemporalEventTriggerTypeOptionsResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForNotebookItemsIntent : INIntent
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable NSString *)content itemType:(INNotebookItemType)itemType status:(INTaskStatus)status location:(nullable CLPlacemark *)location locationSearchType:(INLocationSearchType)locationSearchType dateTime:(nullable INDateComponentsRange *)dateTime dateSearchType:(INDateSearchType)dateSearchType temporalEventTriggerTypes:(INTemporalEventTriggerTypeOptions)temporalEventTriggerTypes taskPriority:(INTaskPriority)taskPriority notebookItemIdentifier:(nullable NSString *)notebookItemIdentifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
@property (readonly, copy, atomic, nullable) NSString *content;
@property (readonly, assign, atomic) INNotebookItemType itemType;
@property (readonly, assign, atomic) INTaskStatus status;
@property (readonly, copy, atomic, nullable) CLPlacemark *location;
@property (readonly, assign, atomic) INLocationSearchType locationSearchType;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateTime;
@property (readonly, assign, atomic) INDateSearchType dateSearchType;
@property (readonly, assign, atomic) INTemporalEventTriggerTypeOptions temporalEventTriggerTypes API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, assign, atomic) INTaskPriority taskPriority API_AVAILABLE(ios(13.0), watchos(6.0));
@property (readonly, copy, atomic, nullable) NSString *notebookItemIdentifier API_AVAILABLE(ios(11.2), watchos(4.2));
@end

@class INSearchForNotebookItemsIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForNotebookItemsIntentHandling <NSObject>
- (void)handleSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent completion:(nonnull void (^)(INSearchForNotebookItemsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent completion:(nonnull void (^)(INSearchForNotebookItemsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTitleForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
- (void)resolveContentForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
- (void)resolveItemTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INNotebookItemTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveItemType(for:with:)")));
- (void)resolveStatusForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTaskStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
- (void)resolveLocationForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocation(for:with:)")));
- (void)resolveLocationSearchTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INLocationSearchTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocationSearchType(for:with:)")));
- (void)resolveDateTimeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateTime(for:with:)")));
- (void)resolveDateSearchTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INDateSearchTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateSearchType(for:with:)")));
- (void)resolveTemporalEventTriggerTypesForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTemporalEventTriggerTypeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTriggerTypes(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
- (void)resolveTaskPriorityForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTaskPriorityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTaskPriority(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
