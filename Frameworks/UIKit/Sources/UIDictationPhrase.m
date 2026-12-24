#import <UIKit/UIKit.h>

// One phrase of dictated text. It is written in Objective-C, not as a Swift `@implementation`, because
// the SDK's header declares the class's two instance variables (private, and not exported), and only an
// Objective-C implementation gives the class variables of those names. Nothing here fills them: a
// program cannot make a phrase with values of its own, and dictation, which would, is not here.

@implementation UIDictationPhrase

// QUIRK: a phrase made with init has no text, though the property is declared non-null, and no other
// readings; observed on Mac Catalyst 27.0, pinned by TextInputTests.
- (NSString *)text {
    return _text;
}

- (NSArray<NSString *> *)alternativeInterpretations {
    return _alternativeInterpretations;
}

@end
