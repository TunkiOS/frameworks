#pragma once
#import <Foundation/NSValue.h>
#import <Foundation/NSDecimal.h>

#ifdef __OBJC__
@interface NSNumber (NSDecimalNumberExtensions)
/// Returns a decimal representation of the number.
@property (readonly) NSDecimal decimalValue;
@end
#endif
