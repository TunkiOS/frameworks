#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>

@class NSError;
@class WebHistoryItem;
@class WebHistoryPrivate;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebHistoryItemsAddedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebHistoryItemsRemovedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebHistoryAllItemsRemovedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebHistoryLoadedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebHistorySavedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebHistoryItemsKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebHistory : NSObject {
@private
    WebHistoryPrivate *_historyPrivate;
}
+ (WebHistory *)optionalSharedHistory;
+ (void)setOptionalSharedHistory:(WebHistory *)history;
- (BOOL)loadFromURL:(NSURL *)URL error:(NSError * *)error;
- (BOOL)saveToURL:(NSURL *)URL error:(NSError * *)error;
- (void)addItems:(NSArray *)newItems;
- (void)removeItems:(NSArray *)items;
- (void)removeAllItems;
@property (readonly, copy, nonatomic) NSArray *orderedLastVisitedDays;
- (NSArray *)orderedItemsLastVisitedOnDay:(NSCalendarDate *)calendarDate;
- (WebHistoryItem *)itemForURL:(NSURL *)URL;
@property (nonatomic) int historyItemLimit;
@property (nonatomic) int historyAgeInDaysLimit;
@end

#ifdef __cplusplus
}
#endif
