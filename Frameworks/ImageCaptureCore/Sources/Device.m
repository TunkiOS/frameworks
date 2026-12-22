#import "Bridge.h"

NSError *ICErrorWithCode(NSInteger code) { return code ? [NSError errorWithDomain:ICErrorDomain code:code userInfo:nil] : nil; }

/// Tells a delegate that a request failed, in the way of the older methods, whose selector ends with the error and the
/// context, after as many objects as `count`.
static void TellFailure(id delegate, SEL selector, id first, NSUInteger count, NSInteger code, void *context) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![delegate respondsToSelector:selector]) return;
        NSInvocation *call = [NSInvocation invocationWithMethodSignature:[delegate methodSignatureForSelector:selector]];
        if (call.methodSignature.numberOfArguments != count + 4) return;
        id none = nil, object = first;
        NSError *error = ICErrorWithCode(code);
        void *contextInfo = context;
        call.selector = selector;
        for (NSUInteger i = 0; i < count; i++) [call setArgument:i ? &none : &object atIndex:i + 2];
        [call setArgument:&error atIndex:count + 2];
        [call setArgument:&contextInfo atIndex:count + 3];
        [call invokeWithTarget:delegate];
    });
}

@interface ICDevice ()
- (NSDictionary *)camera;
- (void)sessionWasOpened;
- (void)sessionWasClosed;
- (void)catalogDidArrive:(NSArray<NSDictionary *> *)items;
@end

@implementation ICDevice {
    __unsafe_unretained id<ICDeviceDelegate> _delegate;
    NSDictionary *_camera;
    NSMutableDictionary *_userData;
    NSString *_autolaunchApplicationPath;
}

- (instancetype)init {
    if ((self = [super init])) {
        _userData = [NSMutableDictionary dictionary];
        _autolaunchApplicationPath = @"";
    }
    return self;
}

- (instancetype)initWithCamera:(NSDictionary *)camera {
    if ((self = [self init])) _camera = [camera copy];
    return self;
}

- (NSDictionary *)camera { return _camera; }
- (id<ICDeviceDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<ICDeviceDelegate>)value { _delegate = value; }
- (ICDeviceType)type { return 0; }
- (NSString *)name { return _camera[@"name"]; }
- (NSString *)productKind { return nil; }
- (CGImageRef)icon { return NULL; }
- (NSString *)systemSymbolName { return !_camera ? nil : _camera[@"mountPoint"] ? @"sdcard" : @"camera"; }
- (NSString *)transportType { return !_camera ? nil : _camera[@"mountPoint"] ? ICTransportTypeMassStorage : ICTransportTypeUSB; }
- (NSString *)locationDescription {
    return !_camera ? nil : _camera[@"mountPoint"] ? ICDeviceLocationDescriptionMassStorage : ICDeviceLocationDescriptionUSB;
}
- (NSString *)UUIDString { return _camera[@"identifier"]; }
- (NSString *)persistentIDString { return _camera[@"identifier"]; }
- (NSMutableDictionary *)userData { return _userData; }
- (NSString *)serialNumberString { return nil; }
- (int)usbLocationID { return [_camera[@"location"] intValue]; }
- (int)usbProductID { return [_camera[@"product"] intValue]; }
- (int)usbVendorID { return [_camera[@"vendor"] intValue]; }
- (NSString *)autolaunchApplicationPath { return _autolaunchApplicationPath; }
- (void)setAutolaunchApplicationPath:(NSString *)value { _autolaunchApplicationPath = [value copy]; }
- (BOOL)isRemote { return NO; }
- (int)moduleExecutableArchitecture { return 0; }

// QUIRK: a device made with init has these, though it is no camera's: observed on macOS 27.0. The test is
// "devices without a camera" in Tests/main.swift.
- (NSString *)modulePath { return @"/System/Library/Image Capture/Devices/PTPCamera.app"; }
- (NSString *)moduleVersion { return @"1.0"; }

- (NSArray<NSString *> *)capabilities {
    if (!_camera) return @[ICCameraDeviceCanAcceptPTPCommands];
    NSMutableArray *capabilities = [NSMutableArray arrayWithObject:ICDeviceCanEjectOrDisconnect];
    if ([_camera[@"canDelete"] boolValue]) [capabilities addObjectsFromArray:@[ICCameraDeviceCanDeleteOneFile, ICCameraDeviceCanDeleteAllFiles]];
    return capabilities;
}

// MARK: Sessions

- (BOOL)hasOpenSession { return _camera && ICConnectionIsOpen(_camera[@"connection"]); }

- (void)sessionWasOpened {}
- (void)sessionWasClosed {}
- (void)catalogDidArrive:(NSArray<NSDictionary *> *)items {}

/// Opens a session and tells the block, or without one the delegate.
- (void)openWithCompletion:(void (^)(NSError *))completion {
    void (^done)(NSInteger) = ^(NSInteger code) {
        if (!code) [self sessionWasOpened];
        if (completion) completion(ICErrorWithCode(code));
        else [self.delegate device:self didOpenSessionWithError:ICErrorWithCode(code)];
    };
    if (!_camera) {
        dispatch_async(dispatch_get_main_queue(), ^{ done(ICReturnDeviceFailedToOpenSession); });
        return;
    }
    ICConnectionOpen(_camera[@"connection"], done, ^(NSArray *items) { [self catalogDidArrive:items]; });
}

- (void)closeWithCompletion:(void (^)(NSError *))completion {
    void (^done)(NSInteger) = ^(NSInteger code) {
        if (!code) [self sessionWasClosed];
        if (completion) completion(ICErrorWithCode(code));
        else [self.delegate device:self didCloseSessionWithError:ICErrorWithCode(code)];
    };
    if (_camera) ICConnectionClose(_camera[@"connection"], done);
    else dispatch_async(dispatch_get_main_queue(), ^{ done(ICReturnSessionNotOpened); });
}

- (void)ejectWithCompletion:(void (^)(NSError *))completion {
    void (^done)(NSInteger) = ^(NSInteger code) {
        id<ICDeviceDelegate> delegate = self.delegate;
        if (completion) completion(ICErrorWithCode(code));
        else if ([delegate respondsToSelector:@selector(device:didEjectWithError:)]) [delegate device:self didEjectWithError:ICErrorWithCode(code)];
    };
    if (!_camera) {
        dispatch_async(dispatch_get_main_queue(), ^{ done(ICReturnConnectionEjectFailed); });
        return;
    }
    ICConnectionEject(_camera[@"connection"], ^{
        [self sessionWasClosed];
        [self.delegate device:self didCloseSessionWithError:nil];
    }, done);
}

- (void)requestOpenSession { [self openWithCompletion:nil]; }
- (void)requestCloseSession { [self closeWithCompletion:nil]; }
- (void)requestEject { [self ejectWithCompletion:nil]; }
- (void)requestEjectOrDisconnect { [self ejectWithCompletion:nil]; }
- (void)requestOpenSessionWithOptions:(NSDictionary<ICSessionOptions, id> *)options completion:(void (^)(NSError *))completion {
    [self openWithCompletion:completion];
}
- (void)requestCloseSessionWithOptions:(NSDictionary<ICSessionOptions, id> *)options completion:(void (^)(NSError *))completion {
    [self closeWithCompletion:completion];
}
- (void)requestEjectWithCompletion:(void (^)(NSError *))completion { [self ejectWithCompletion:completion]; }

- (void)wasRemoved {
    ICConnectionDetach(_camera[@"connection"]);
    [self sessionWasClosed];
    [self.delegate didRemoveDevice:self];
}

// MARK: Requests no device here takes

/// A device is never shared here, so there is nobody to give it to.
- (void)requestYield {}

- (void)requestSendMessage:(unsigned int)messageCode outData:(NSData *)data maxReturnedDataSize:(unsigned int)maxReturnedDataSize sendMessageDelegate:(id)delegate didSendMessageSelector:(SEL)selector contextInfo:(void *)contextInfo {
    dispatch_async(dispatch_get_main_queue(), ^{
        // didSendMessage:inData:error:contextInfo:, whose first argument is a number.
        void (*send)(id, SEL, unsigned int, NSData *, NSError *, void *) = (void *)[delegate methodForSelector:selector];
        if ([delegate respondsToSelector:selector]) send(delegate, selector, messageCode, nil, ICErrorWithCode(ICReturnFailedToCompleteSendMessageRequest), contextInfo);
    });
}
@end

@implementation ICCameraDevice {
    ICMediaPresentation _mediaPresentation;
    void (^_ptpEventHandler)(NSData *);
    /// All the items, each after its folder.
    NSArray<ICCameraItem *> *_items;
    NSUInteger _percent;
}

- (instancetype)init {
    if ((self = [super init])) {
        _mediaPresentation = ICMediaPresentationConvertedAssets;
        _items = @[];
    }
    return self;
}

- (ICDeviceType)type { return (ICDeviceType)(ICDeviceTypeCamera | ICDeviceLocationTypeLocal); }
- (NSString *)productKind { return @"Camera"; }
- (NSString *)mountPoint { return self.camera[@"mountPoint"]; }
- (BOOL)isEjectable { return self.camera != nil; }
- (BOOL)isLocked { return NO; }
- (BOOL)isAccessRestrictedAppleDevice { return NO; }
- (BOOL)iCloudPhotosEnabled { return NO; }
- (ICMediaPresentation)mediaPresentation { return _mediaPresentation; }
- (void)setMediaPresentation:(ICMediaPresentation)value { _mediaPresentation = value; }
- (NSTimeInterval)timeOffset { return 0; }
- (BOOL)batteryLevelAvailable { return NO; }
- (NSUInteger)batteryLevel { return 0; }

// MARK: Contents

- (NSArray<ICCameraItem *> *)items { @synchronized(self) { return _items; } }
- (void)setItems:(NSArray<ICCameraItem *> *)items percent:(NSUInteger)percent {
    @synchronized(self) {
        _items = [items copy];
        _percent = percent;
    }
}

- (NSArray *)itemsPassing:(BOOL (^)(ICCameraItem *item))test {
    NSArray *items = self.items;
    return [items objectsAtIndexes:[items indexesOfObjectsPassingTest:^(ICCameraItem *item, NSUInteger index, BOOL *stop) { return test(item); }]];
}

- (NSUInteger)contentCatalogPercentCompleted { @synchronized(self) { return _percent; } }
- (NSArray<ICCameraItem *> *)contents { return [self itemsPassing:^(ICCameraItem *item) { return (BOOL)(item.parentFolder == nil); }]; }
- (NSArray<ICCameraItem *> *)mediaFiles { return [self itemsPassing:^(ICCameraItem *item) { return item.isMedia; }]; }
- (NSArray<NSString *> *)filesOfType:(NSString *)fileUTType {
    return [[self itemsPassing:^(ICCameraItem *item) { return [item.UTI isEqualToString:fileUTType]; }] valueForKey:@"name"];
}

- (void)sessionWasClosed { [self setItems:@[] percent:0]; }

- (void)catalogDidArrive:(NSArray<NSDictionary *> *)entries {
    NSMutableArray<ICCameraItem *> *items = [NSMutableArray array];
    for (NSDictionary *entry in entries) {
        NSNumber *place = entry[@"parent"];
        ICCameraFolder *parent = place ? (ICCameraFolder *)items[place.unsignedIntegerValue] : nil;
        Class class = [entry[@"isFolder"] boolValue] ? ICCameraFolder.class : ICCameraFile.class;
        ICCameraItem *item = [[class alloc] initWithItem:entry device:self parent:parent];
        [parent addItem:item];
        [items addObject:item];
    }
    [self setItems:items percent:100];
    id<ICCameraDeviceDelegate> delegate = (id)self.delegate;
    if (items.count && [delegate respondsToSelector:@selector(cameraDevice:didAddItems:)]) [delegate cameraDevice:self didAddItems:items];
    if ([delegate respondsToSelector:@selector(deviceDidBecomeReady:)]) [delegate deviceDidBecomeReady:self];
    if ([delegate respondsToSelector:@selector(deviceDidBecomeReadyWithCompleteContentCatalog:)]) [delegate deviceDidBecomeReadyWithCompleteContentCatalog:self];
}

// MARK: Files

- (NSProgress *)downloadFile:(ICCameraFile *)file options:(NSDictionary *)options completion:(void (^)(NSString *, NSError *))completion {
    NSProgress *progress = [NSProgress discreteProgressWithTotalUnitCount:MAX(file.fileSize, 1)];
    void (^done)(NSString *, NSInteger) = ^(NSString *name, NSInteger code) {
        if (!code) progress.completedUnitCount = progress.totalUnitCount;
        if (code || ![options[ICDeleteAfterSuccessfulDownload] boolValue]) return completion(name, ICErrorWithCode(code));
        [self deleteItems:@[file] completion:^(NSArray *deleted, NSArray *kept, NSError *error) { completion(name, nil); }];
    };
    if (!self.camera || !file.entry) {
        dispatch_async(dispatch_get_main_queue(), ^{ done(nil, ICReturnSessionNotOpened); });
        return progress;
    }
    NSURL *folder = options[ICDownloadsDirectoryURL];
    if (!folder) folder = [NSFileManager.defaultManager URLsForDirectory:NSPicturesDirectory inDomains:NSUserDomainMask].firstObject;
    ICConnectionDownload(self.camera[@"connection"], file.entry, folder.path ?: @"", options[ICSaveAsFilename], [options[ICOverwrite] boolValue], done);
    return progress;
}

- (void)readFile:(ICCameraFile *)file offset:(off_t)offset length:(off_t)length completion:(void (^)(NSData *, NSError *))completion {
    if (self.camera && file.entry) {
        ICConnectionRead(self.camera[@"connection"], file.entry, offset, length, ^(NSData *data, NSInteger code) { completion(data, ICErrorWithCode(code)); });
    } else {
        dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnSessionNotOpened)); });
    }
}

/// Deletes the items that are files of this camera, and forgets those that are gone.
- (void)deleteItems:(NSArray<ICCameraItem *> *)items completion:(void (^)(NSArray *deleted, NSArray *kept, NSError *error))completion {
    NSMutableArray *mine = [NSMutableArray array], *kept = [NSMutableArray array];
    for (ICCameraItem *item in items) [item.device == self && item.entry ? mine : kept addObject:item];
    void (^done)(NSArray *, NSInteger) = ^(NSArray<NSNumber *> *results, NSInteger code) {
        NSMutableArray<ICCameraItem *> *deleted = [NSMutableArray array];
        for (NSUInteger i = 0; i < mine.count; i++) [results[i].boolValue ? deleted : kept addObject:mine[i]];
        if (deleted.count) {
            NSMutableArray *rest = [self.items mutableCopy];
            [rest removeObjectsInArray:deleted];
            [self setItems:rest percent:self.contentCatalogPercentCompleted];
            for (ICCameraItem *item in deleted) [item.parentFolder removeItem:item];
            id<ICCameraDeviceDelegate> delegate = (id)self.delegate;
            if ([delegate respondsToSelector:@selector(cameraDevice:didRemoveItems:)]) [delegate cameraDevice:self didRemoveItems:deleted];
        }
        completion(deleted, kept, ICErrorWithCode(code ?: kept.count ? ICReturnDeleteFilesFailed : 0));
    };
    if (mine.count) ICConnectionDelete(self.camera[@"connection"], [mine valueForKey:@"entry"], done);
    else dispatch_async(dispatch_get_main_queue(), ^{ done(@[], 0); });
}

- (void)requestReadDataFromFile:(ICCameraFile *)file atOffset:(off_t)offset length:(off_t)length readDelegate:(id)readDelegate didReadDataSelector:(SEL)selector contextInfo:(void *)contextInfo {
    [self readFile:file offset:offset length:length completion:^(NSData *data, NSError *error) {
        // didReadData:fromFile:error:contextInfo:
        if (![readDelegate respondsToSelector:selector]) return;
        void (*send)(id, SEL, NSData *, ICCameraFile *, NSError *, void *) = (void *)[readDelegate methodForSelector:selector];
        send(readDelegate, selector, data, file, error, contextInfo);
    }];
}

- (void)requestDownloadFile:(ICCameraFile *)file options:(NSDictionary<ICDownloadOption, id> *)options downloadDelegate:(id<ICCameraDeviceDownloadDelegate>)downloadDelegate didDownloadSelector:(SEL)selector contextInfo:(void *)contextInfo {
    [self downloadFile:file options:options completion:^(NSString *name, NSError *error) {
        // didDownloadFile:error:options:contextInfo:, where the options also say what name the file got.
        NSObject *delegate = (id)downloadDelegate;
        if (![delegate respondsToSelector:selector]) return;
        NSMutableDictionary *results = [NSMutableDictionary dictionaryWithDictionary:options ?: @{}];
        results[ICSavedFilename] = name;
        void (*send)(id, SEL, ICCameraFile *, NSError *, NSDictionary *, void *) = (void *)[delegate methodForSelector:selector];
        send(delegate, selector, file, error, results, contextInfo);
    }];
}

- (void)requestDeleteFiles:(NSArray<ICCameraItem *> *)files {
    [self deleteItems:files completion:^(NSArray *deleted, NSArray *kept, NSError *error) {
        id<ICCameraDeviceDelegate> delegate = (id)self.delegate;
        if ([delegate respondsToSelector:@selector(cameraDevice:didCompleteDeleteFilesWithError:)]) [delegate cameraDevice:self didCompleteDeleteFilesWithError:error];
    }];
}

- (NSProgress *)requestDeleteFiles:(NSArray<ICCameraItem *> *)files deleteFailed:(void (^)(NSDictionary<ICDeleteError, ICCameraItem *> *))deleteFailed completion:(void (^)(NSDictionary<ICDeleteResult, NSArray<ICCameraItem *> *> *, NSError *))completion {
    NSProgress *progress = [NSProgress discreteProgressWithTotalUnitCount:files.count];
    NSString *reason = [self.capabilities containsObject:ICCameraDeviceCanDeleteOneFile] ? ICDeleteErrorFileMissing : ICDeleteErrorReadOnly;
    [self deleteItems:files completion:^(NSArray *deleted, NSArray *kept, NSError *error) {
        progress.completedUnitCount = progress.totalUnitCount;
        for (ICCameraItem *item in kept) deleteFailed(@{reason: item});
        completion(@{ICDeleteSuccessful: deleted, ICDeleteFailed: kept, ICDeleteCanceled: @[]}, error);
    }];
    return progress;
}

// Requests are answered in turn, and one that began isn't interrupted.
- (void)cancelDownload {}
- (void)cancelDelete {}

// MARK: Requests no camera here takes

- (void)requestSyncClock {}
- (BOOL)tetheredCaptureEnabled { return NO; }

- (void)failWithCode:(NSInteger)code {
    dispatch_async(dispatch_get_main_queue(), ^{
        id<ICDeviceDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:@selector(device:didEncounterError:)]) [delegate device:self didEncounterError:ICErrorWithCode(code)];
    });
}
- (void)requestTakePicture { [self failWithCode:ICReturnDeviceFailedToTakePicture]; }
- (void)requestEnableTethering { [self failWithCode:ICReturnFailedToEnableTethering]; }
- (void)requestDisableTethering { [self failWithCode:ICReturnFailedToDisableTethering]; }

- (void)requestUploadFile:(NSURL *)fileURL options:(NSDictionary<ICUploadOption, id> *)options uploadDelegate:(id)uploadDelegate didUploadSelector:(SEL)selector contextInfo:(void *)contextInfo {
    // didUploadFile:error:contextInfo:
    TellFailure(uploadDelegate, selector, fileURL, 1, ICReturnUploadFailed, contextInfo);
}

- (void (^)(NSData *))ptpEventHandler { return _ptpEventHandler; }
- (void)setPtpEventHandler:(void (^)(NSData *))value { _ptpEventHandler = [value copy]; }

- (void)requestSendPTPCommand:(NSData *)command outData:(NSData *)data sendCommandDelegate:(id)sendCommandDelegate didSendCommandSelector:(SEL)selector contextInfo:(void *)contextInfo {
    // didSendPTPCommand:inData:response:error:contextInfo:
    TellFailure(sendCommandDelegate, selector, command, 3, ICReturnPTPFailedToSendCommand, contextInfo);
}

- (void)requestSendPTPCommand:(NSData *)ptpCommand outData:(NSData *)ptpData completion:(void (^)(NSData *, NSData *, NSError *))completion {
    dispatch_async(dispatch_get_main_queue(), ^{ completion([NSData data], [NSData data], ICErrorWithCode(ICReturnPTPFailedToSendCommand)); });
}
@end
