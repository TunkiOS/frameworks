#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@class WebFrame;

@interface NSObject(WebPlugInContainer)
- (void)webPlugInContainerLoadRequest:(NSURLRequest *)request inFrame:(NSString *)target;
- (void)webPlugInContainerShowStatus:(NSString *)message;
@property (readonly, nonatomic, strong) NSColor *webPlugInContainerSelectionColor;
@property (readonly, nonatomic, strong) WebFrame *webFrame;
@end
