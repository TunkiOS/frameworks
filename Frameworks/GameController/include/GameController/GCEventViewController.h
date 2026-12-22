#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/NSViewController.h>
#else
#import <UIKit/UIViewController.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0))
#if TARGET_OS_OSX
@interface GCEventViewController : NSViewController
#else
@interface GCEventViewController : UIViewController
#endif
@property (nonatomic) BOOL controllerUserInteractionEnabled;
@end

#ifdef __cplusplus
}
#endif
