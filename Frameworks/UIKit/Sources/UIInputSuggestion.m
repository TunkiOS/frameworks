#import <UIKit/UIKit.h>

// Suggestions are made by the system's keyboard, which is not here: a bare
// suggestion holds nothing, and a reply suggestion made by a program has no
// text.
//
// QUIRK: smartReply is declared nonnull and is nil for a suggestion a program
// makes; observed by key-value coding on Mac Catalyst 27.0, pinned by
// TextInputTests. Swift cannot return nil for a nonnull property, so these
// classes are written in Objective-C.

@implementation UIInputSuggestion
@end

@implementation UISmartReplySuggestion
@end
