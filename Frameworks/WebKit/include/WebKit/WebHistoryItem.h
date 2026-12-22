#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@class WebHistoryItemPrivate;
@class NSURL;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebHistoryItemChangedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebHistoryItem : NSObject <NSCopying> {
@private
    WebHistoryItemPrivate *_private;
}
- (instancetype)initWithURLString:(NSString *)URLString title:(NSString *)title lastVisitedTimeInterval:(NSTimeInterval)time;
@property (readonly, copy, nonatomic) NSString *originalURLString;
@property (readonly, copy, nonatomic) NSString *URLString;
@property (readonly, copy, nonatomic) NSString *title;
@property (readonly, nonatomic) NSTimeInterval lastVisitedTimeInterval;
@property (copy, nonatomic) NSString *alternateTitle;
@property (readonly, nonatomic, strong) NSImage *icon;
@end

#ifdef __cplusplus
}
#endif
