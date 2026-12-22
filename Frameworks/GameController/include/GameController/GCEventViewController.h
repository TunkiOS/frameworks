#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/NSViewController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
@interface GCEventViewController : NSViewController
@property (nonatomic) BOOL controllerUserInteractionEnabled;
@end

#ifdef __cplusplus
}
#endif
