#import <UIKit/UIKit.h>

// One phrase of dictated text. It is written in Objective-C, not as a Swift `@implementation`, because
// the SDK's header declares the class's two instance variables (private, and not exported), and only an
// Objective-C implementation gives the class variables of those names. Nothing here fills them: a
// program cannot make a phrase with values of its own, and dictation, which would, is not here.

// QUIRK: a phrase can be archived, though the SDK does not declare it, and phrases are equal when their text and
// other readings are; observed on Mac Catalyst 27.0, pinned by runValueArchivingTests.
@interface UIDictationPhrase () <NSSecureCoding>
@end

static BOOL Same(id a, id b) { return a == b || [a isEqual:b]; }

@implementation UIDictationPhrase

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    if (_text) [coder encodeObject:_text forKey:@"Text"];
    if (_alternativeInterpretations) [coder encodeObject:_alternativeInterpretations forKey:@"AlternativeInterpretations"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _text = [[coder decodeObjectOfClass:NSString.class forKey:@"Text"] copy];
        _alternativeInterpretations = [[coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, NSString.class, nil]
                                                             forKey:@"AlternativeInterpretations"] copy];
    }
    return self;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UIDictationPhrase.class]) return NO;
    UIDictationPhrase *other = object;
    return Same(other->_text, _text) && Same(other->_alternativeInterpretations, _alternativeInterpretations);
}

- (NSUInteger)hash { return _text.hash; }

- (NSString *)description {
    return [NSString stringWithFormat:@"UIDictationPhrase ... text: (%@), alternativeInterpretations: (%@)", _text,
            [_alternativeInterpretations componentsJoinedByString:@", "] ?: @""];
}

// QUIRK: a phrase made with init has no text, though the property is declared non-null, and no other
// readings; observed on Mac Catalyst 27.0, pinned by TextInputTests.
- (NSString *)text {
    return _text;
}

- (NSArray<NSString *> *)alternativeInterpretations {
    return _alternativeInterpretations;
}

@end
