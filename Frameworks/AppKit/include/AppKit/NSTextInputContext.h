#import <Foundation/Foundation.h>
#import <AppKit/NSView.h>

@class NSEvent;
@protocol NSTextInputClient;

NS_ASSUME_NONNULL_BEGIN

/// The name of a keyboard input source, such as a keyboard layout.
typedef NSString *NSTextInputSourceIdentifier __attribute__((swift_bridged_typedef));

/// The link between a text view and the text input system: it turns the key
/// events given to it into text to insert and commands to run in its client,
/// by the standard key bindings.
@interface NSTextInputContext : NSObject
/// The input context of the key window's first responder, if it has one.
@property (class, readonly, strong, nullable) NSTextInputContext *currentInputContext NS_SWIFT_NAME(current);
/// A context for a client, which it does not retain.
- (instancetype)initWithClient:(id<NSTextInputClient>)client NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The view the context inserts text into and sends commands to.
@property (readonly) id<NSTextInputClient> client;
/// Whether the client takes glyph information with marked text.
@property BOOL acceptsGlyphInfo;
/// The locales whose input sources may be used in the client; nil for all.
@property (copy, nullable) NSArray<NSString *> *allowedInputSourceLocales;
/// Makes the context the one in use.
- (void)activate;
/// Stops using the context.
- (void)deactivate;
/// Gives the client the text or the command of a key down event; whether the context took the event.
- (BOOL)handleEvent:(NSEvent *)event;
/// Forgets the text being composed: the client unmarks it.
- (void)discardMarkedText;
/// Tells the context that the positions of the client's characters changed.
- (void)invalidateCharacterCoordinates;
/// Tells the context the client begins scrolling or zooming.
- (void)textInputClientWillStartScrollingOrZooming;
/// Tells the context the client ended scrolling or zooming.
- (void)textInputClientDidEndScrollingOrZooming;
/// Tells the context the client's selection changed.
- (void)textInputClientDidUpdateSelection;
/// Tells the context the client scrolled.
- (void)textInputClientDidScroll;
/// The input sources the client may use.
@property (readonly, nullable) NSArray<NSTextInputSourceIdentifier> *keyboardInputSources;
/// The input source in use.
@property (copy, nullable) NSTextInputSourceIdentifier selectedKeyboardInputSource;
/// The name to show for an input source.
+ (nullable NSString *)localizedNameForInputSource:(NSTextInputSourceIdentifier)inputSourceIdentifier;
@end

@interface NSView (NSTextInputContext)
/// A context of the view's own when it takes text input, made when first asked for; nil for other views.
@property (readonly, strong, nullable) NSTextInputContext *inputContext;
@end

NS_ASSUME_NONNULL_END
