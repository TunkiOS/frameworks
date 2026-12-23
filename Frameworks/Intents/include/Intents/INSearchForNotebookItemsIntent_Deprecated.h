#pragma once
#include <os/availability.h>
#import <Intents/INSearchForNotebookItemsIntent.h>

/// Older ways to make a request to search for notebook items.
@interface INSearchForNotebookItemsIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable NSString *)content itemType:(INNotebookItemType)itemType status:(INTaskStatus)status location:(nullable CLPlacemark *)location locationSearchType:(INLocationSearchType)locationSearchType dateTime:(nullable INDateComponentsRange *)dateTime dateSearchType:(INDateSearchType)dateSearchType API_DEPRECATED("No longer supported.", ios(11.0, 11.2), watchos(4.0, 4.2));
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable NSString *)content itemType:(INNotebookItemType)itemType status:(INTaskStatus)status location:(nullable CLPlacemark *)location locationSearchType:(INLocationSearchType)locationSearchType dateTime:(nullable INDateComponentsRange *)dateTime dateSearchType:(INDateSearchType)dateSearchType notebookItemIdentifier:(nullable NSString *)notebookItemIdentifier API_DEPRECATED("No longer supported.", ios(11.2, 13.0), watchos(4.2, 6.0));
@end
