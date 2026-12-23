#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>

@class CIFilter;

/// Makes the filters that were registered with it.
@protocol CIFilterConstructor
/// A new filter of that name.
- (nullable CIFilter *)filterWithName:(nonnull NSString *)name;
@end

#endif
