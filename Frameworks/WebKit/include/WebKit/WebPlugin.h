#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@interface NSObject(WebPlugIn)
- (void)webPlugInInitialize;
- (void)webPlugInStart;
- (void)webPlugInStop;
- (void)webPlugInDestroy;
- (void)webPlugInSetIsSelected:(BOOL)isSelected;
@property (readonly, nonatomic, strong) id objectForWebScript;
- (void)webPlugInMainResourceDidReceiveResponse:(NSURLResponse *)response API_AVAILABLE(macos(10.6));
- (void)webPlugInMainResourceDidReceiveData:(NSData *)data API_AVAILABLE(macos(10.6));
- (void)webPlugInMainResourceDidFailWithError:(NSError *)error API_AVAILABLE(macos(10.6));
- (void)webPlugInMainResourceDidFinishLoading API_AVAILABLE(macos(10.6));
@end
