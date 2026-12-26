/* Sizes in bytes as text. See NSByteCountFormatter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_BYTECOUNTFORMATTER_H
#define _SYSROOT_NS_BYTECOUNTFORMATTER_H

#include <Foundation/NSFormatter.h>
#include <Foundation/NSMeasurement.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, NSByteCountFormatterUnits) {
    /* Whatever suits the platform. */
    NSByteCountFormatterUseDefault = 0,
    NSByteCountFormatterUseBytes = 1UL << 0,
    NSByteCountFormatterUseKB = 1UL << 1,
    NSByteCountFormatterUseMB = 1UL << 2,
    NSByteCountFormatterUseGB = 1UL << 3,
    NSByteCountFormatterUseTB = 1UL << 4,
    NSByteCountFormatterUsePB = 1UL << 5,
    NSByteCountFormatterUseEB = 1UL << 6,
    NSByteCountFormatterUseZB = 1UL << 7,
    NSByteCountFormatterUseYBOrHigher = 0xff00,
    NSByteCountFormatterUseAll = 0xffff
} NS_SWIFT_NAME(ByteCountFormatter.Units);

/* Whether 1000 or 1024 bytes make a kilobyte: as the Finder has it, as
 * memory has it, or one of the two. */
typedef NS_ENUM(NSInteger, NSByteCountFormatterCountStyle) {
    NSByteCountFormatterCountStyleFile = 0,
    NSByteCountFormatterCountStyleMemory = 1,
    NSByteCountFormatterCountStyleDecimal = 2,
    NSByteCountFormatterCountStyleBinary = 3
} NS_SWIFT_NAME(ByteCountFormatter.CountStyle);

FOUNDATION_EXPORT NS_SWIFT_NAME(ByteCountFormatter)
@interface NSByteCountFormatter : NSFormatter

- (NSString *)stringFromByteCount:(long long)bytes;
- (nullable NSString *)stringForObjectValue:(nullable id)object;
+ (NSString *)stringFromByteCount:(long long)bytes countStyle:(NSByteCountFormatterCountStyle)style;
- (NSString *)stringFromMeasurement:(NSMeasurement<NSUnitInformationStorage *> *)measurement;
+ (NSString *)stringFromMeasurement:(NSMeasurement<NSUnitInformationStorage *> *)measurement
                         countStyle:(NSByteCountFormatterCountStyle)style;

@property NSByteCountFormatterUnits allowedUnits;
@property NSByteCountFormatterCountStyle countStyle;

/* What is written: "Zero" for 0, the unit, the number, and in parentheses
 * the exact number. */
@property BOOL allowsNonnumericFormatting;
@property BOOL includesUnit;
@property BOOL includesCount;
@property BOOL includesActualByteCount;
/* More digits for larger sizes, and zeros at the end of them. */
@property (getter=isAdaptive) BOOL adaptive;
@property BOOL zeroPadsFractionDigits;
@property NSFormattingContext formattingContext;

@end

NS_ASSUME_NONNULL_END

#endif
