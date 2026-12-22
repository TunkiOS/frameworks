#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@interface ASKPluginObject : NSObject
+ (void)pluginDidLoad:(NSBundle *)bundle;
@end
