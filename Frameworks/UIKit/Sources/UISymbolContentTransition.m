#import <UIKit/UIKit.h>

// Symbol content transitions: a Symbols transition and options, held as
// copies. The Symbols classes are looked up by name, so this needs only
// their public Objective-C interface (copying and coding) at run time.

@implementation UISymbolContentTransition {
    NSSymbolContentTransition *_contentTransition;
    NSSymbolEffectOptions *_options;
}

+ (BOOL)supportsSecureCoding { return YES; }

/// The default options of the Symbols framework, or nil without it.
static id DefaultOptions(void) {
    Class options = NSClassFromString(@"NSSymbolEffectOptions");
    return [options respondsToSelector:@selector(options)] ? [options performSelector:@selector(options)] : nil;
}

- (instancetype)initWithCompatTransition:(NSSymbolContentTransition *)transition options:(NSSymbolEffectOptions *)options {
    if ((self = [super init])) {
        _contentTransition = [(id)transition copy];
        _options = [(id)(options ?: DefaultOptions()) copy];
    }
    return self;
}

// QUIRK: the transition and options are kept as copies, and a copy of the
// whole is a new object; observed on Mac Catalyst 27.0, pinned by
// runVisualEffectTests.
+ (instancetype)transitionWithContentTransition:(NSSymbolContentTransition *)contentTransition {
    return [[self alloc] initWithCompatTransition:contentTransition options:nil];
}

+ (instancetype)transitionWithContentTransition:(NSSymbolContentTransition *)contentTransition options:(NSSymbolEffectOptions *)options {
    return [[self alloc] initWithCompatTransition:contentTransition options:options];
}

- (NSSymbolContentTransition *)contentTransition { return _contentTransition; }
- (NSSymbolEffectOptions *)options { return _options; }

- (id)copyWithZone:(NSZone *)zone {
    return [[[self class] allocWithZone:zone] initWithCompatTransition:_contentTransition options:_options];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_contentTransition forKey:@"ContentTransition"];
    [coder encodeObject:_options forKey:@"Options"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    Class transition = NSClassFromString(@"NSSymbolContentTransition"), options = NSClassFromString(@"NSSymbolEffectOptions");
    if (transition == Nil || options == Nil) return nil;
    id decodedTransition = [coder decodeObjectOfClass:transition forKey:@"ContentTransition"];
    id decodedOptions = [coder decodeObjectOfClass:options forKey:@"Options"];
    if (decodedTransition == nil) return nil;
    return [self initWithCompatTransition:decodedTransition options:decodedOptions];
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; contentTransition: %@; options: %@>", NSStringFromClass([self class]), self, _contentTransition, _options];
}

@end
