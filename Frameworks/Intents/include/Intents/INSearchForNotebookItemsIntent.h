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

/// A request to search for notebook items.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForNotebookItemsIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable NSString *)content itemType:(INNotebookItemType)itemType status:(INTaskStatus)status location:(nullable CLPlacemark *)location locationSearchType:(INLocationSearchType)locationSearchType dateTime:(nullable INDateComponentsRange *)dateTime dateSearchType:(INDateSearchType)dateSearchType temporalEventTriggerTypes:(INTemporalEventTriggerTypeOptions)temporalEventTriggerTypes taskPriority:(INTaskPriority)taskPriority notebookItemIdentifier:(nullable NSString *)notebookItemIdentifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0), macos(10.15));
/// Its title.
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
/// The content.
@property (readonly, copy, atomic, nullable) NSString *content;
/// The item type.
@property (readonly, assign, atomic) INNotebookItemType itemType;
/// How it is.
@property (readonly, assign, atomic) INTaskStatus status;
/// The location.
@property (readonly, copy, atomic, nullable) CLPlacemark *location;
/// The location search type.
@property (readonly, assign, atomic) INLocationSearchType locationSearchType;
/// The date time.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateTime;
/// The date search type.
@property (readonly, assign, atomic) INDateSearchType dateSearchType;
/// The temporal event trigger types.
@property (readonly, assign, atomic) INTemporalEventTriggerTypeOptions temporalEventTriggerTypes API_AVAILABLE(ios(13.0), watchos(6.0));
/// The task priority.
@property (readonly, assign, atomic) INTaskPriority taskPriority API_AVAILABLE(ios(13.0), watchos(6.0));
/// The notebook item identifier.
@property (readonly, copy, atomic, nullable) NSString *notebookItemIdentifier API_AVAILABLE(ios(11.2), watchos(4.2));
@end

@class INSearchForNotebookItemsIntentResponse;

/// Something that can search for notebook items.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForNotebookItemsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent completion:(nonnull void (^)(INSearchForNotebookItemsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent completion:(nonnull void (^)(INSearchForNotebookItemsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the title, and calls the block with what the app makes of it.
- (void)resolveTitleForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
/// Looks at the content, and calls the block with what the app makes of it.
- (void)resolveContentForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
/// Looks at the item type, and calls the block with what the app makes of it.
- (void)resolveItemTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INNotebookItemTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveItemType(for:with:)")));
/// Looks at the status, and calls the block with what the app makes of it.
- (void)resolveStatusForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTaskStatusResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveStatus(for:with:)")));
/// Looks at the location, and calls the block with what the app makes of it.
- (void)resolveLocationForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocation(for:with:)")));
/// Looks at the location search type, and calls the block with what the app makes of it.
- (void)resolveLocationSearchTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INLocationSearchTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocationSearchType(for:with:)")));
/// Looks at the date time, and calls the block with what the app makes of it.
- (void)resolveDateTimeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateTime(for:with:)")));
/// Looks at the date search type, and calls the block with what the app makes of it.
- (void)resolveDateSearchTypeForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INDateSearchTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateSearchType(for:with:)")));
/// Looks at the temporal event trigger types, and calls the block with what the app makes of it.
- (void)resolveTemporalEventTriggerTypesForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTemporalEventTriggerTypeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemporalEventTriggerTypes(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
/// Looks at the task priority, and calls the block with what the app makes of it.
- (void)resolveTaskPriorityForSearchForNotebookItems:(nonnull INSearchForNotebookItemsIntent *)intent withCompletion:(nonnull void (^)(INTaskPriorityResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTaskPriority(for:with:)"))) API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif
