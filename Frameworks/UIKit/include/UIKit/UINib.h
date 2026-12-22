#import <Foundation/Foundation.h>
#import <UIKit/UINibLoading.h>

NS_ASSUME_NONNULL_BEGIN

/// A compiled Interface Builder file, read once and instantiated as often
/// as wanted.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(4.0), macCatalyst(13.1))
@interface UINib : NSObject

/// The nib of a name in a bundle, or in the main bundle. A missing nib
/// raises when it is instantiated.
+ (UINib *)nibWithNibName:(NSString *)name bundle:(nullable NSBundle *)bundleOrNil NS_SWIFT_NAME(nib(nibName:bundle:)) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// A nib from a compiled file's bytes.
+ (UINib *)nibWithData:(NSData *)data bundle:(nullable NSBundle *)bundleOrNil NS_SWIFT_NAME(nib(data:bundle:)) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Makes the nib's objects with the owner in place of File's Owner; the
/// top-level objects, placeholders left out.
- (NSArray *)instantiateWithOwner:(nullable id)ownerOrNil options:(nullable NSDictionary<UINibOptionsKey, id> *)optionsOrNil API_AVAILABLE(ios(4.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
