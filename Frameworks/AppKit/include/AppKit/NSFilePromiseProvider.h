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

/// Reads a file promise from a pasteboard and, once the drop is accepted, has the promised files written to a folder.
API_UNAVAILABLE(macCatalyst)
@interface NSFilePromiseReceiver : NSObject <NSPasteboardReading>
/// The pasteboard types of a file promise, for a view to register for drags of them.
@property (class, readonly, copy) NSArray<NSString *> *readableDraggedTypes;
/// The types of the promised files' content.
@property (copy, readonly) NSArray<NSString *> *fileTypes;
/// The names of the files written; empty until they are asked for.
@property (copy, readonly) NSArray<NSString *> *fileNames;
/// Has the promised files written into the folder, calling the reader on the queue with each file's URL, or with an error when it could not be written.
- (void)receivePromisedFilesAtDestination:(NSURL *)destinationDir options:(NSDictionary *)options operationQueue:(NSOperationQueue *)operationQueue reader:(void (^)(NSURL *fileURL, NSError * _Nullable errorOrNil))reader;
@end

NS_ASSUME_NONNULL_END
