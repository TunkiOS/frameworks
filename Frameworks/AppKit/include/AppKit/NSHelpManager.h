#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// Keeps the context help of objects. There is no help viewer here, so
/// books neither register nor open.
@interface NSHelpManager : NSObject

/// The application's help manager.
@property (class, readonly, strong) NSHelpManager *sharedHelpManager NS_SWIFT_NAME(shared);
/// Whether a click shows context help rather than acting.
@property (class, getter=isContextHelpModeActive) BOOL contextHelpModeActive;
/// Sets the context help of an object.
- (void)setContextHelp:(NSAttributedString *)attrString forObject:(id)object;
/// Removes the context help of an object.
- (void)removeContextHelpForObject:(id)object;
/// The context help of an object.
- (nullable NSAttributedString *)contextHelpForObject:(id)object;
/// Shows an object's context help; nothing is shown here, and whether it has help is returned.
- (BOOL)showContextHelpForObject:(id)object locationHint:(NSPoint)pt;
/// Opens a help book at an anchor; nothing opens here.
- (void)openHelpAnchor:(NSHelpAnchorName)anchor inBook:(nullable NSHelpBookName)book;
/// Searches a help book; nothing opens here.
- (void)findString:(NSString *)query inBook:(nullable NSHelpBookName)book;
/// Registers a bundle's help books; there is nowhere to register them here.
- (BOOL)registerBooksInBundle:(NSBundle *)bundle;

@end

/// Context help kept among a bundle's resources.
@interface NSBundle (NSBundleHelpExtension)
/// The help of the key in the bundle's Help.plist, a dictionary of RTF, RTFD or plain text by key; nil when there is none.
- (nullable NSAttributedString *)contextHelpForKey:(NSHelpManagerContextHelpKey)key API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
