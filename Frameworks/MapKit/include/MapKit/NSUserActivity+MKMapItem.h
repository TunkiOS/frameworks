#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MKMapItem;

/// What the user looks at can be a place.
@interface NSUserActivity(MKMapItem)
/// The place.
@property (nonatomic, strong) MKMapItem *mapItem API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end
