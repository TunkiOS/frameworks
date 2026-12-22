#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The source of an AppleScript as styled text.
@interface NSAppleScript (NSExtensions)
/// The source, set in the script editor's font, once the script is compiled; nil before then or when there is no source.
@property (nullable, readonly, strong) NSAttributedString *richTextSource API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
