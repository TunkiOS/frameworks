#import <Foundation/Foundation.h>
#import <AppKit/NSPasteboard.h>

@protocol NSFilePromiseProviderDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Writes the promise of a file to a pasteboard, for a drag; the delegate names and writes the file.
@interface NSFilePromiseProvider : NSObject <NSPasteboardWriting>
/// The type of the promised file's content.
@property (copy) NSString *fileType;
/// The object that names and writes the file.
@property (weak, nullable) id <NSFilePromiseProviderDelegate> delegate;
/// Anything the program keeps with the provider.
@property (strong, nullable) id userInfo;
/// A provider of a file of the type, named and written by the delegate.
- (instancetype)initWithFileType:(NSString *)fileType delegate:(id <NSFilePromiseProviderDelegate>)delegate;
/// A provider of no type and no delegate yet.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
