// What an element says beyond its label and value.
#import <Accessibility/Accessibility.h>

@implementation AXCustomContent

- (instancetype)initWithAttributedLabel:(NSAttributedString *)label attributedValue:(NSAttributedString *)value {
    self = [super init];
    _attributedLabel = [label copy] ?: [[NSAttributedString alloc] init];
    _attributedValue = [value copy] ?: [[NSAttributedString alloc] init];
    return self;
}

+ (instancetype)customContentWithLabel:(NSString *)label value:(NSString *)value {
    return [[self alloc] initWithAttributedLabel:[[NSAttributedString alloc] initWithString:label ?: @""]
                                 attributedValue:[[NSAttributedString alloc] initWithString:value ?: @""]];
}

+ (instancetype)customContentWithAttributedLabel:(NSAttributedString *)label attributedValue:(NSAttributedString *)value {
    return [[self alloc] initWithAttributedLabel:label attributedValue:value];
}

- (NSString *)label { return _attributedLabel.string; }
- (NSString *)value { return _attributedValue.string; }

// QUIRK: Apple's returns the same object, although its importance can change; seen on macOS 27.0 (Tests/main.swift, testCustomContent).
- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:AXCustomContent.class]) return NO;
    AXCustomContent *other = object;
    return _importance == other.importance && [_attributedLabel isEqual:other.attributedLabel] && [_attributedValue isEqual:other.attributedValue];
}
- (NSUInteger)hash { return self.label.hash ^ self.value.hash; }

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p>: label: %@, value: %@", self.class, self, self.label, self.value];
}

+ (BOOL)supportsSecureCoding { return YES; }

// The keys are those Apple's archives have.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.label forKey:@"label"];
    [coder encodeObject:self.value forKey:@"value"];
    [coder encodeObject:_attributedLabel forKey:@"attributedLabel"];
    [coder encodeObject:_attributedValue forKey:@"attributedValue"];
    [coder encodeInteger:_importance forKey:@"importance"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSAttributedString * (^text)(NSString *, NSString *) = ^(NSString *attributedKey, NSString *plainKey) {
        NSAttributedString *attributed = [coder decodeObjectOfClass:NSAttributedString.class forKey:attributedKey];
        if (attributed) return attributed;
        NSString *plain = [coder decodeObjectOfClass:NSString.class forKey:plainKey];
        return [[NSAttributedString alloc] initWithString:plain ?: @""];
    };
    self = [self initWithAttributedLabel:text(@"attributedLabel", @"label") attributedValue:text(@"attributedValue", @"value")];
    _importance = [coder decodeIntegerForKey:@"importance"];
    return self;
}

@end
