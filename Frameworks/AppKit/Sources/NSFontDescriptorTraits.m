#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSFontDescriptor (AppKitSymbolicTraitsLookup)
- (nullable NSFontDescriptor *)_appKitFontDescriptorWithSymbolicTraits:(NSFontDescriptorSymbolicTraits)symbolicTraits;
@end

@implementation NSFontDescriptor (NSFontDescriptorSymbolicTraits)

// QUIRK: the system answers nil, where its header promises a descriptor, when
// the font has no face with the traits; observed on macOS 27.0.1, pinned by
// FontDescriptorTests. Swift cannot return nil from a nonnull method, so the
// answer of the Swift look-up is passed on here.
- (NSFontDescriptor *)fontDescriptorWithSymbolicTraits:(NSFontDescriptorSymbolicTraits)symbolicTraits {
    return (NSFontDescriptor *)[self _appKitFontDescriptorWithSymbolicTraits:symbolicTraits];
}

@end

NS_ASSUME_NONNULL_END
#endif
