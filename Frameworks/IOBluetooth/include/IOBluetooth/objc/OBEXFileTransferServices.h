#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/OBEX.h>
#import <IOBluetooth/objc/IOBluetoothOBEXSession.h>

@class BluetoothFileReference;

#ifdef __cplusplus
extern "C" {
#endif

/// Sends files to a device and fetches them.
API_UNAVAILABLE(ios, watchos, tvos)
@interface OBEXFileTransferServices : NSObject {
@private
    id mOBEXFileGet;
    id mOBEXFilePut;
    BluetoothFileReference *mFolderListingFileRef;
    int mActionCommand;
    int mSavedCommand;
    NSString *mActionArgument1;
    NSString *mActionArgument2;
    NSString *mActionArgument3;
    NSString *mCurrentRemoteDirectory;
    BOOL mActionInProgress;
    BOOL mWeOpenedTheOBEXConnection;
    BOOL mHasTargetHeader;
    id mDelegate;
    BOOL mAbortedByOwner;
    BOOL mWeAreAborting;
    NSTimer *mInactivityTimer;
    IOBluetoothOBEXSession *mOBEXSession;
    OBEXMaxPacketLength mMaxPacketLength;
    OBEXError mConnectionID;
    id mPUTProgress;
    id mGETProgress;
    void *mReserved1;
    void *mReserved2;
}
/// Is told of everything.
@property (assign) id delegate;
/// Makes one for a session.
+ (instancetype)withOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession;
/// Makes one for a session.
- (instancetype)initWithOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession;
/// The folder it is in.
- (NSString *)currentPath;
/// Whether something is going on.
- (BOOL)isBusy;
/// Whether it is connected.
- (BOOL)isConnected;
/// Connects for files.
- (OBEXError)connectToFTPService;
/// Connects for sending objects only.
- (OBEXError)connectToObjectPushService;
/// Leaves.
- (OBEXError)disconnect;
/// Goes to the top folder.
- (OBEXError)changeCurrentFolderToRoot;
/// Goes to the folder above.
- (OBEXError)changeCurrentFolderBackward;
/// Goes into a folder.
- (OBEXError)changeCurrentFolderForwardToPath:(NSString *)inDirName;
/// Makes a folder.
- (OBEXError)createFolder:(NSString *)inDirName;
/// Deletes a file or folder.
- (OBEXError)removeItem:(NSString *)inItemName;
/// Asks what is in the folder.
- (OBEXError)retrieveFolderListing;
/// Sends a file.
- (OBEXError)sendFile:(NSString *)inLocalPathAndName;
/// Fetches a file.
- (OBEXError)copyRemoteFile:(NSString *)inRemoteFileName toLocalPath:(NSString *)inLocalPathAndName;
/// Sends data as a file.
- (OBEXError)sendData:(NSData *)inData type:(NSString *)inType name:(NSString *)inName;
/// Fetches the owner's card.
- (OBEXError)getDefaultVCard:(NSString *)inLocalPathAndName;
/// Breaks off what is going on.
- (OBEXError)abort;
@end

/// The key for progress: bytes transferred.
extern CFStringRef kFTSProgressBytesTransferredKey;
/// The key for progress: bytes total.
extern CFStringRef kFTSProgressBytesTotalKey;
/// The key for progress: percentage.
extern CFStringRef kFTSProgressPercentageKey;
/// The key for progress: precentage.
extern CFStringRef kFTSProgressPrecentageKey;
/// The key for progress: estimated time.
extern CFStringRef kFTSProgressEstimatedTimeKey;
/// The key for progress: time elapsed.
extern CFStringRef kFTSProgressTimeElapsedKey;
/// The key for progress: transfer rate.
extern CFStringRef kFTSProgressTransferRateKey;
/// The key for a file in a folder: its name.
extern CFStringRef kFTSListingNameKey;
/// The key for a file in a folder: its type.
extern CFStringRef kFTSListingTypeKey;
/// The key for a file in a folder: its size.
extern CFStringRef kFTSListingSizeKey;

/// What is in a folder.
enum FTSFileType {
    /// A folder.
    kFTSFileTypeFolder = 1,
    /// A file.
    kFTSFileTypeFile = 2
};

/// What a delegate can be told.
API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(OBEXFileTransferServicesDelegate)
/// It is connected, or that failed.
- (void)fileTransferServicesConnectionComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
/// It has left.
- (void)fileTransferServicesDisconnectionComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
/// It has broken off.
- (void)fileTransferServicesAbortComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
/// Something was deleted, or that failed.
- (void)fileTransferServicesRemoveItemComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError removedItem:(NSString *)inItemName;
/// A folder was made, or that failed.
- (void)fileTransferServicesCreateFolderComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError folder:(NSString *)inFolderName;
/// It is in another folder, or that failed.
- (void)fileTransferServicesPathChangeComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError finalPath:(NSString *)inPath;
/// What is in the folder.
- (void)fileTransferServicesRetrieveFolderListingComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError listing:(NSArray *)inListing;
/// The file can be sent now, or that failed.
- (void)fileTransferServicesFilePreparationComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
/// How far sending is.
- (void)fileTransferServicesSendFileProgress:(OBEXFileTransferServices *)inServices transferProgress:(NSDictionary *)inProgressDescription;
/// The file was sent, or that failed.
- (void)fileTransferServicesSendFileComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
/// How far fetching is.
- (void)fileTransferServicesCopyRemoteFileProgress:(OBEXFileTransferServices *)inServices transferProgress:(NSDictionary *)inProgressDescription;
/// The file was fetched, or that failed.
- (void)fileTransferServicesCopyRemoteFileComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
@end

#ifdef __cplusplus
}
#endif
