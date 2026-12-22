#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/OBEX.h>
#import <IOBluetooth/objc/IOBluetoothOBEXSession.h>

@class BluetoothFileReference;

#ifdef __cplusplus
extern "C" {
#endif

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
@property (assign) id delegate;
+ (instancetype)withOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession;
- (instancetype)initWithOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession;
- (NSString *)currentPath;
- (BOOL)isBusy;
- (BOOL)isConnected;
- (OBEXError)connectToFTPService;
- (OBEXError)connectToObjectPushService;
- (OBEXError)disconnect;
- (OBEXError)changeCurrentFolderToRoot;
- (OBEXError)changeCurrentFolderBackward;
- (OBEXError)changeCurrentFolderForwardToPath:(NSString *)inDirName;
- (OBEXError)createFolder:(NSString *)inDirName;
- (OBEXError)removeItem:(NSString *)inItemName;
- (OBEXError)retrieveFolderListing;
- (OBEXError)sendFile:(NSString *)inLocalPathAndName;
- (OBEXError)copyRemoteFile:(NSString *)inRemoteFileName toLocalPath:(NSString *)inLocalPathAndName;
- (OBEXError)sendData:(NSData *)inData type:(NSString *)inType name:(NSString *)inName;
- (OBEXError)getDefaultVCard:(NSString *)inLocalPathAndName;
- (OBEXError)abort;
@end

extern CFStringRef kFTSProgressBytesTransferredKey;
extern CFStringRef kFTSProgressBytesTotalKey;
extern CFStringRef kFTSProgressPercentageKey;
extern CFStringRef kFTSProgressPrecentageKey;
extern CFStringRef kFTSProgressEstimatedTimeKey;
extern CFStringRef kFTSProgressTimeElapsedKey;
extern CFStringRef kFTSProgressTransferRateKey;
extern CFStringRef kFTSListingNameKey;
extern CFStringRef kFTSListingTypeKey;
extern CFStringRef kFTSListingSizeKey;

enum FTSFileType {
    kFTSFileTypeFolder = 1,
    kFTSFileTypeFile = 2
};

API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(OBEXFileTransferServicesDelegate)
- (void)fileTransferServicesConnectionComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
- (void)fileTransferServicesDisconnectionComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
- (void)fileTransferServicesAbortComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
- (void)fileTransferServicesRemoveItemComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError removedItem:(NSString *)inItemName;
- (void)fileTransferServicesCreateFolderComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError folder:(NSString *)inFolderName;
- (void)fileTransferServicesPathChangeComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError finalPath:(NSString *)inPath;
- (void)fileTransferServicesRetrieveFolderListingComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError listing:(NSArray *)inListing;
- (void)fileTransferServicesFilePreparationComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
- (void)fileTransferServicesSendFileProgress:(OBEXFileTransferServices *)inServices transferProgress:(NSDictionary *)inProgressDescription;
- (void)fileTransferServicesSendFileComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
- (void)fileTransferServicesCopyRemoteFileProgress:(OBEXFileTransferServices *)inServices transferProgress:(NSDictionary *)inProgressDescription;
- (void)fileTransferServicesCopyRemoteFileComplete:(OBEXFileTransferServices *)inServices error:(OBEXError)inError;
@end

#ifdef __cplusplus
}
#endif
