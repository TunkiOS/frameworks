#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A pair of a typed form and the text it stands for, such as a shortcut and its phrase.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UILexiconEntry : NSObject <NSCopying>
/// The text to put in the document.
@property (nonatomic, readonly, null_unspecified) NSString *documentText;
/// What the person types for it.
@property (nonatomic, readonly, null_unspecified) NSString *userInput;
@end

/// The entries a custom keyboard may offer as it types: the person's shortcuts, contacts' names and the like.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UILexicon : NSObject <NSCopying>
/// The entries.
@property (nonatomic, readonly) NSArray<UILexiconEntry *> *entries;
@end

NS_ASSUME_NONNULL_END
