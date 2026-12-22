#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface DRMSFFormatter : NSFormatter {
@private
    NSString *_format;
}
- (id)initWithFormat:(NSString *)format;
- (NSString *)format;
- (void)setFormat:(NSString *)format;
@end
