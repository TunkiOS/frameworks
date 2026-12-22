#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MKMapItem;

@interface NSUserActivity(MKMapItem)
@property (nonatomic, strong) MKMapItem *mapItem API_AVAILABLE(macos(10.12), tvos(10.0), watchos(3.0));
@end
