#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@protocol NSSpeechRecognizerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Listens for spoken commands of a list and tells its delegate the one heard.
@interface NSSpeechRecognizer : NSObject

/// Starts listening for the commands.
- (void)startListening;
/// Stops listening.
- (void)stopListening;
/// The object told of the commands heard.
@property (nullable, weak) id<NSSpeechRecognizerDelegate> delegate;
/// The commands listened for.
@property (nullable, copy) NSArray<NSString *> *commands;
/// The heading the commands are shown under.
@property (nullable, copy) NSString *displayedCommandsTitle;
/// Whether it listens only while the application is in front.
@property BOOL listensInForegroundOnly;
/// Whether other recognizers stop listening while it listens.
@property BOOL blocksOtherRecognizers;

@end

/// Making a recognizer; NSObject's initializer serves.
@interface NSSpeechRecognizer (NSSpeechRecognizerCreation)
/// A recognizer with no commands, not listening.
- (nullable instancetype)init;
@end

NS_ASSUME_NONNULL_END
