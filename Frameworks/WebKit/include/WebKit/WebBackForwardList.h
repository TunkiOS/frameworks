#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>

@class WebHistoryItem;
@class WebBackForwardListPrivate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface WebBackForwardList : NSObject {
@private
    WebBackForwardListPrivate *_private;
}
- (void)addItem:(WebHistoryItem *)item;
- (void)goBack;
- (void)goForward;
- (void)goToItem:(WebHistoryItem *)item;
@property (readonly, nonatomic, strong) WebHistoryItem *backItem;
@property (readonly, nonatomic, strong) WebHistoryItem *currentItem;
@property (readonly, nonatomic, strong) WebHistoryItem *forwardItem;
- (NSArray *)backListWithLimit:(int)limit;
- (NSArray *)forwardListWithLimit:(int)limit;
@property (nonatomic) int capacity;
@property (readonly, nonatomic) int backListCount;
@property (readonly, nonatomic) int forwardListCount;
- (BOOL)containsItem:(WebHistoryItem *)item;
- (WebHistoryItem *)itemAtIndex:(int)index;
@end

@interface WebBackForwardList(WebBackForwardListDeprecated)
- (void)setPageCacheSize:(NSUInteger)size;
- (NSUInteger)pageCacheSize;
@end

#ifdef __cplusplus
}
#endif
