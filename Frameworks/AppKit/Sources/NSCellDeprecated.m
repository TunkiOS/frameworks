// The interfaces cells and controls had before formatters, and the
// mnemonics macOS never used. Swift cannot see methods deprecated this early,
// so they are written here. A number kind becomes a number formatter; a
// mnemonic is never kept, and a title given with one loses its first
// ampersand.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

/// The key of the number kind last given to a cell.
static char NSCellEntryTypeKey;

/// The string with its first ampersand taken out.
static NSString *NSCellStringWithoutMnemonic(NSString *string) {
    if (string == nil) return @"";
    NSRange ampersand = [string rangeOfString:@"&"];
    return ampersand.location == NSNotFound ? string : [string stringByReplacingCharactersInRange:ampersand withString:@""];
}

/// A number formatter that writes plain digits.
static NSNumberFormatter *NSCellPlainNumberFormatter(void) {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;
    formatter.usesGroupingSeparator = NO;
    return formatter;
}

@implementation NSCell (NSDeprecated)

- (NSInteger)entryType {
    return [objc_getAssociatedObject(self, &NSCellEntryTypeKey) integerValue];
}

// QUIRK: the kind reads back as 0, 1 and 2 for those numbers, 1 for 5, and 6
// for 3, 4, 6 and 7, and 0 gives no formatter; observed on macOS 27.0.1,
// pinned by CellTests.
- (void)setEntryType:(NSInteger)type {
    static const NSInteger readBack[] = {0, 1, 2, 6, 6, 1, 6, 6};
    NSInteger kind = (type >= 0 && type < 8) ? readBack[type] : type;
    objc_setAssociatedObject(self, &NSCellEntryTypeKey, @(kind), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (type == 0) return;
    NSNumberFormatter *formatter = NSCellPlainNumberFormatter();
    if (type == 1 || type == 5) formatter.allowsFloats = NO;
    if (type == 1 || type == 3 || type == 7) formatter.minimum = @0;
    self.formatter = formatter;
}

- (BOOL)isEntryAcceptable:(NSString *)string {
    NSFormatter *formatter = self.formatter;
    if (formatter == nil) return YES;
    id value = nil;
    return [formatter getObjectValue:&value forString:string errorDescription:NULL];
}

- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits {
    NSNumberFormatter *formatter = NSCellPlainNumberFormatter();
    if (autoRange) {
        formatter.maximumFractionDigits = 16;
    } else {
        formatter.maximumIntegerDigits = leftDigits;
        formatter.minimumFractionDigits = rightDigits;
        formatter.maximumFractionDigits = rightDigits;
    }
    self.formatter = formatter;
}

- (void)setMnemonicLocation:(NSUInteger)location {}

- (NSUInteger)mnemonicLocation { return NSNotFound; }

- (NSString *)mnemonic { return @""; }

// QUIRK: only the first ampersand goes, so "&&" keeps one; observed on macOS
// 27.0.1 with NSButtonCell, pinned by CellTests.
- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.title = NSCellStringWithoutMnemonic(stringWithAmpersand);
}

@end

@implementation NSControl (NSDeprecated)

- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits {
    [self.cell setFloatingPointFormat:autoRange left:leftDigits right:rightDigits];
    self.needsDisplay = YES;
}

@end

@implementation NSButtonCell (NSDeprecated)

- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.title = NSCellStringWithoutMnemonic(stringWithAmpersand);
}

- (void)setAlternateTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.alternateTitle = NSCellStringWithoutMnemonic(stringWithAmpersand);
}

- (void)setAlternateMnemonicLocation:(NSUInteger)location {}

- (NSUInteger)alternateMnemonicLocation { return NSNotFound; }

- (NSString *)alternateMnemonic { return @""; }

@end

@implementation NSButton (NSDeprecated)

- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.title = NSCellStringWithoutMnemonic(stringWithAmpersand);
}

@end

@implementation NSFormCell (NSDeprecated)

- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    self.title = NSCellStringWithoutMnemonic(stringWithAmpersand);
}

@end

#endif
