#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A key of the options a nib is instantiated with.
typedef NSString *UINibOptionsKey NS_TYPED_ENUM NS_SWIFT_NAME(UINib.OptionsKey);

/// The option giving the objects a nib's placeholders stand for, a
/// dictionary from each placeholder's identifier to its object.
extern UINibOptionsKey const UINibExternalObjects NS_SWIFT_NAME(UINib.OptionsKey.externalObjects) API_AVAILABLE(ios(3.0), macCatalyst(13.1));

@interface NSBundle (UINibLoadingAdditions)
/// Instantiates the bundle's nib of a name with an owner; the top-level
/// objects. Raises if the bundle has no such nib.
- (nullable NSArray *)loadNibNamed:(NSString *)name owner:(nullable id)owner options:(nullable NSDictionary<UINibOptionsKey, id> *)options API_AVAILABLE(ios(2.0), macCatalyst(13.1));
@end

@interface NSObject (UINibLoadingAdditions)
/// Sent to each object a nib makes once all its connections are made.
- (void)awakeFromNib NS_REQUIRES_SUPER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Sent by Interface Builder before it draws a designable object; does
/// nothing at run time.
- (void)prepareForInterfaceBuilder API_AVAILABLE(ios(8.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
