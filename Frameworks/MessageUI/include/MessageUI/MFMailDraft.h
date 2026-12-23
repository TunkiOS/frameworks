#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A mail that isn't sent yet.
@interface MFMailDraft : NSObject
/// Makes a draft from its parts.
- (instancetype)initWithSubject:(NSString *)subject body:(NSAttributedString *)body from:(NSString *)from to:(NSArray<NSString *> *)to cc:(NSArray<NSString *> *)cc;
/// The address it comes from.
@property (nonatomic, nullable, readonly) NSString *from;
/// Its subject.
@property (nonatomic, nonnull, readonly) NSString *subject;
/// Its text.
@property (nonatomic, nonnull, readonly) NSAttributedString *body;
/// The addresses it goes to.
@property (nonatomic, nonnull, readonly) NSArray<NSString *> *to;
/// The addresses that get a copy.
@property (nonatomic, nonnull, readonly) NSArray<NSString *> *cc;
@end

NS_ASSUME_NONNULL_END
