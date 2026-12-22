#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface DRMSF : NSNumber {
@private
    NSInteger _value;
}
+ (DRMSF *)msf;
+ (DRMSF *)msfWithFrames:(UInt32)frames;
+ (DRMSF *)msfWithString:(NSString *)string;
- (id)initWithFrames:(UInt32)frames;
- (id)initWithString:(NSString *)string;
- (UInt32)minutes;
- (UInt32)seconds;
- (UInt32)frames;
- (UInt32)sectors;
- (DRMSF *)msfByAdding:(DRMSF *)msf;
- (DRMSF *)msfBySubtracting:(DRMSF *)msf;
- (NSString *)description;
- (NSString *)descriptionWithFormat:(NSString *)format;
- (BOOL)isEqualToMSF:(DRMSF *)otherDRMSF;
@end
