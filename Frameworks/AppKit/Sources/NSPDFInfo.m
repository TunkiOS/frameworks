#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@implementation NSPDFInfo {
    NSMutableDictionary<NSPrintInfoAttributeKey, id> *_attributes;
}

/// No file yet, the extension hidden, no tags, upright on the shared settings' paper.
- (instancetype)init {
    if ((self = [super init])) {
        _fileExtensionHidden = YES;
        _tagNames = @[];
        _orientation = NSPaperOrientationPortrait;
        _paperSize = [NSPrintInfo sharedPrintInfo].paperSize;
        _attributes = [NSMutableDictionary dictionary];
    }
    return self;
}

- (NSMutableDictionary<NSPrintInfoAttributeKey, id> *)attributes {
    return _attributes;
}

/// Another info of the same choices, with its own copy of the attributes.
- (id)copyWithZone:(nullable NSZone *)zone {
    NSPDFInfo *copy = [[[self class] allocWithZone:zone] init];
    copy.URL = self.URL;
    copy.fileExtensionHidden = self.fileExtensionHidden;
    copy.tagNames = self.tagNames;
    copy.orientation = self.orientation;
    copy.paperSize = self.paperSize;
    [copy->_attributes setDictionary:_attributes];
    return copy;
}

// QUIRK: the keys and the paper size written as a string are those of the
// system's archive of a PDF info (macOS 27.0.1, read back from a keyed
// archive). Pinned by PrintingServicesTests.
- (void)encodeWithCoder:(NSCoder *)coder {
    if (self.URL != nil) [coder encodeObject:self.URL forKey:@"NSURL"];
    [coder encodeBool:self.fileExtensionHidden forKey:@"NSFileExtensionHidden"];
    [coder encodeObject:self.tagNames forKey:@"NSTagNames"];
    [coder encodeInteger:self.orientation forKey:@"NSOrientation"];
    [coder encodeObject:NSStringFromSize(self.paperSize) forKey:@"NSPaperSize"];
    [coder encodeObject:_attributes forKey:@"NSAttributes"];
}

// QUIRK: an archived PDF info does not decode: the system answers nil for
// its own archives (macOS 27.0.1, decoding the root object of a keyed
// archive, secure coding off). Pinned by PrintingServicesTests.
- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    return nil;
}

@end

NS_ASSUME_NONNULL_END
#endif
