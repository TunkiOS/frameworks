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
/// A view controller that decides if controllers work its views.
@interface GCEventViewController : NSViewController
#else
/// A view controller that decides if controllers work its views.
@interface GCEventViewController : UIViewController
#endif
/// Whether controllers act on views, like keys do. If not, only this framework tells of them.
@property (nonatomic) BOOL controllerUserInteractionEnabled;
@end

#ifdef __cplusplus
}
#endif
