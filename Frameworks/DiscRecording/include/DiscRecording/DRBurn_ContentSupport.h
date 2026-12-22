#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRBurn.h>
#import <AvailabilityMacros.h>

@interface DRBurn(ImageContentCreation)
+ (id)layoutForImageFile:(NSString *)path;
@end
