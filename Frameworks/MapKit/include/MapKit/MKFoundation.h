#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Availability.h>

// The classes of the platform's user interface that MapKit builds on.
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#define _MKView NSView
#define _MKViewController NSViewController
#define _MKImage NSImage
#define _MKColor NSColor
#define _MKEdgeInsets NSEdgeInsets
#else
#import <UIKit/UIKit.h>
#define _MKView UIView
#define _MKViewController UIViewController
#define _MKImage UIImage
#define _MKColor UIColor
#define _MKEdgeInsets UIEdgeInsets
#endif
