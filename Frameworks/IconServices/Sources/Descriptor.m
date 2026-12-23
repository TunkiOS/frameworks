#import <IconServices/IconServices.h>
#import <IconFoundation/IconFoundation.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");
__asm__(".linker_option \"-framework\", \"IconFoundation\"");

NSString *const kISImageDescriptorHomeScreen = @"com.apple.IconServices.ImageDescriptor.HomeScreen";
NSString *const kISImageDescriptorTableUIName = @"com.apple.IconServices.ImageDescriptor.TableUIName";
NSString *const kISImageDescriptorSpotlight = @"com.apple.IconServices.ImageDescriptor.Spotlight";

@implementation ISImageDescriptor

// QUIRK: a name that nobody knows gives a descriptor of no size, not nil. The sizes and this were observed on macOS 27.0, and are pinned by
// the public tests ("descriptors").
+ (instancetype)imageDescriptorNamed:(NSString *)name {
    NSDictionary<NSString *, NSNumber *> *sides = @{kISImageDescriptorHomeScreen: @60, kISImageDescriptorTableUIName: @28, kISImageDescriptorSpotlight: @40};
    double side = sides[name].doubleValue;
    return [[self alloc] initWithSize:CGSizeMake(side, side) scale:2];
}
- (instancetype)initWithSize:(CGSize)size scale:(double)scale {
    if ((self = [super init])) {
        _size = size;
        _scale = scale;
        _shouldApplyMask = _drawBadge = YES;
    }
    return self;
}
- (instancetype)init { return [self initWithSize:CGSizeMake(32, 32) scale:2]; }

- (id)copyWithZone:(NSZone *)zone {
    ISImageDescriptor *copy = [[self.class allocWithZone:zone] initWithSize:_size scale:_scale];
    copy->_appearance = _appearance;
    copy->_shouldApplyMask = _shouldApplyMask;
    copy->_drawBorder = _drawBorder;
    copy->_drawBadge = _drawBadge;
    copy->_selectedVariant = _selectedVariant;
    copy->_templateVariant = _templateVariant;
    copy->_ignoreCache = _ignoreCache;
    copy->_tintColor = _tintColor;
    return copy;
}
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:ISImageDescriptor.class]) return NO;
    ISImageDescriptor *other = object;
    return CGSizeEqualToSize(_size, other->_size) && _scale == other->_scale && _appearance == other->_appearance && _shouldApplyMask == other->_shouldApplyMask
        && _drawBorder == other->_drawBorder && _drawBadge == other->_drawBadge && _selectedVariant == other->_selectedVariant
        && _templateVariant == other->_templateVariant && (_tintColor == other->_tintColor || [_tintColor isEqual:other->_tintColor]);
}
- (NSUInteger)hash { return (NSUInteger)(_size.width * 7919 + _size.height * 31 + _scale) ^ (NSUInteger)_appearance; }
- (NSString *)description { return [NSString stringWithFormat:@"<ISImageDescriptor: %p> (%.2f, %.2f)@%gx", self, _size.width, _size.height, _scale]; }

@end
