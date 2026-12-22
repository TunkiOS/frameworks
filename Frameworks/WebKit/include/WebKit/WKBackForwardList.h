#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKBackForwardListItem.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKBackForwardList : NSObject
@property (readonly, nonatomic, strong, nullable) WKBackForwardListItem *currentItem;
@property (readonly, nonatomic, strong, nullable) WKBackForwardListItem *backItem;
@property (readonly, nonatomic, strong, nullable) WKBackForwardListItem *forwardItem;
- (nullable WKBackForwardListItem *)itemAtIndex:(NSInteger)index;
@property (readonly, copy, nonatomic) NSArray<WKBackForwardListItem *> * _Nonnull backList;
@property (readonly, copy, nonatomic) NSArray<WKBackForwardListItem *> * _Nonnull forwardList;
@end

#ifdef __cplusplus
}
#endif
