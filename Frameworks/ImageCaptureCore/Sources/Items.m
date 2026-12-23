#import "Bridge.h"

@implementation ICCameraItem {
    NSDictionary *_item;
    __weak ICCameraDevice *_device;
    __weak ICCameraFolder *_parent;
    NSMutableDictionary *_userData;
}

- (instancetype)initWithItem:(NSDictionary *)item device:(ICCameraDevice *)device parent:(ICCameraFolder *)parent {
    if ((self = [self init])) {
        _item = item;
        _device = device;
        _parent = parent;
        _userData = [NSMutableDictionary dictionary];
    }
    return self;
}

- (id)entry { return _item[@"entry"]; }
- (BOOL)isMedia { return [_item[@"isMedia"] boolValue]; }
- (off_t)byteCount { return [_item[@"size"] longLongValue]; }

- (ICCameraDevice *)device { return _device; }
- (ICCameraFolder *)parentFolder { return _parent; }
- (NSString *)name { return _item[@"name"]; }
- (NSString *)UTI { return _item[@"type"]; }
- (NSString *)fileSystemPath {
    NSString *mountPoint = _item ? _device.mountPoint : nil;
    return [[mountPoint stringByAppendingPathComponent:_item[@"folder"]] stringByAppendingPathComponent:_item[@"name"]];
}
- (BOOL)isLocked { return NO; }
- (BOOL)isRaw { return [_item[@"isRaw"] boolValue]; }
- (BOOL)isInTemporaryStore { return NO; }
- (NSDate *)creationDate { return _item[@"date"]; }
- (NSDate *)modificationDate { return _item[@"date"]; }
- (NSMutableDictionary *)userData { return _userData; }
- (unsigned int)ptpObjectHandle { return 0; }
- (BOOL)wasAddedAfterContentCatalogCompleted { return NO; }

// Pictures aren't decoded here, so there are no thumbnails and no metadata.
- (CGImageRef)thumbnail { return NULL; }
- (CGImageRef)thumbnailIfAvailable { return NULL; }
- (CGImageRef)largeThumbnailIfAvailable { return NULL; }
- (NSDictionary *)metadata { return nil; }
- (NSDictionary<NSString *, id> *)metadataIfAvailable { return nil; }
- (void)flushThumbnailCache {}
- (void)flushMetadataCache {}

- (void)requestThumbnail {
    dispatch_async(dispatch_get_main_queue(), ^{
        ICCameraDevice *device = self.device;
        id<ICCameraDeviceDelegate> delegate = (id)device.delegate;
        if ([delegate respondsToSelector:@selector(cameraDevice:didReceiveThumbnail:forItem:error:)]) {
            [delegate cameraDevice:device didReceiveThumbnail:NULL forItem:self error:ICErrorWithCode(ICReturnThumbnailNotAvailable)];
        }
    });
}

- (void)requestMetadata {
    dispatch_async(dispatch_get_main_queue(), ^{
        ICCameraDevice *device = self.device;
        id<ICCameraDeviceDelegate> delegate = (id)device.delegate;
        if ([delegate respondsToSelector:@selector(cameraDevice:didReceiveMetadata:forItem:error:)]) {
            [delegate cameraDevice:device didReceiveMetadata:nil forItem:self error:ICErrorWithCode(ICReturnMetadataNotAvailable)];
        }
    });
}
@end

@interface ICCameraItem (Size)
- (off_t)byteCount;
@end

@implementation ICCameraFolder {
    NSMutableArray<ICCameraItem *> *_contents;
}

- (instancetype)init {
    if ((self = [super init])) _contents = [NSMutableArray array];
    return self;
}

- (void)addItem:(ICCameraItem *)item { @synchronized(self) { [_contents addObject:item]; } }
- (void)removeItem:(ICCameraItem *)item { @synchronized(self) { [_contents removeObjectIdenticalTo:item]; } }
- (NSArray<ICCameraItem *> *)contents { @synchronized(self) { return [_contents copy]; } }
@end

@implementation ICCameraFile {
    ICEXIFOrientationType _orientation;
}

- (off_t)fileSize { return self.byteCount; }
- (NSString *)originalFilename { return self.name; }
- (NSDate *)fileCreationDate { return self.creationDate; }
- (NSDate *)fileModificationDate { return self.modificationDate; }
- (ICEXIFOrientationType)orientation { return _orientation; }
- (void)setOrientation:(ICEXIFOrientationType)value { _orientation = value; }

// What a camera, or the picture's own metadata, would have to tell.
- (NSInteger)width { return 0; }
- (NSInteger)height { return 0; }
- (NSString *)createdFilename { return nil; }
- (double)duration { return 0; }
- (BOOL)highFramerate { return NO; }
- (BOOL)timeLapse { return NO; }
- (BOOL)firstPicked { return NO; }
- (NSString *)originatingAssetID { return nil; }
- (NSString *)groupUUID { return nil; }
- (NSString *)gpsString { return nil; }
- (NSString *)relatedUUID { return nil; }
- (NSString *)burstUUID { return nil; }
- (BOOL)burstFavorite { return NO; }
- (BOOL)burstPicked { return NO; }
- (NSArray<ICCameraItem *> *)sidecarFiles { return @[]; }
- (ICCameraFile *)pairedRawImage { return nil; }
- (NSDate *)exifCreationDate { return nil; }
- (NSDate *)exifModificationDate { return nil; }

// How fingerprints are made isn't documented, so there are none.
- (NSString *)fingerprint { return nil; }
+ (NSString *)fingerprintForFileAtURL:(NSURL *)url { return nil; }
- (void)requestFingerprintWithCompletion:(void (^)(NSString *, NSError *))completion {
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnCodeObjectCouldNotBeRead)); });
}

- (void)requestThumbnailDataWithOptions:(NSDictionary<ICCameraItemThumbnailOption, id> *)options completion:(void (^)(NSData *, NSError *))completion {
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnThumbnailNotAvailable)); });
}
- (void)requestMetadataDictionaryWithOptions:(NSDictionary<ICCameraItemMetadataOption, id> *)options completion:(void (^)(NSDictionary *, NSError *))completion {
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnMetadataNotAvailable)); });
}

- (NSProgress *)requestDownloadWithOptions:(NSDictionary<ICDownloadOption, id> *)options completion:(void (^)(NSString *, NSError *))completion {
    ICCameraDevice *device = self.device;
    if (device) return [device downloadFile:self options:options completion:completion];
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnSessionNotOpened)); });
    return nil;
}

- (void)requestReadDataAtOffset:(off_t)offset length:(off_t)length completion:(void (^)(NSData *, NSError *))completion {
    ICCameraDevice *device = self.device;
    if (device) return [device readFile:self offset:offset length:length completion:completion];
    dispatch_async(dispatch_get_main_queue(), ^{ completion(nil, ICErrorWithCode(ICReturnSessionNotOpened)); });
}

- (void)requestSecurityScopedURLWithCompletion:(void (^)(NSURL *, NSError *))completion {
#if TARGET_OS_OSX
    NSString *path = self.fileSystemPath;
#else
    NSString *path = nil;
#endif
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(path ? [NSURL fileURLWithPath:path] : nil, path ? nil : ICErrorWithCode(ICReturnCodeObjectDoesNotExist));
    });
}
@end
