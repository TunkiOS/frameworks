#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <objc/objc.h>

/// What a bundle's main class has.
@protocol CIPlugInRegistration
/// Prepares the bundle, and tells whether it can be used.
- (BOOL)load:(void *)host;
@end

#endif
