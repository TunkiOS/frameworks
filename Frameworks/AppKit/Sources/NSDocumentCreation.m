#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

static NSDate *_Nullable modificationDateOfFile(NSURL *url) {
    NSDate *date = nil;
    [url getResourceValue:&date forKey:NSURLContentModificationDateKey error:NULL];
    return date;
}

@implementation NSDocument (NSDocumentCreation)

- (nullable instancetype)initWithType:(NSString *)typeName error:(NSError **)outError {
    self = [self init];
    if (self) self.fileType = typeName;
    return self;
}

- (nullable instancetype)initWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName error:(NSError **)outError {
    self = [self init];
    if (!self) return nil;
    self.fileURL = url;
    self.fileType = typeName;
    if (![self readFromURL:url ofType:typeName error:outError]) return nil;
    self.fileModificationDate = modificationDateOfFile(url);
    return self;
}

// With a file other than the document's own, the document starts out edited.
- (nullable instancetype)initForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(NSURL *)contentsURL ofType:(NSString *)typeName error:(NSError **)outError {
    self = [self init];
    if (!self) return nil;
    self.fileType = typeName;
    if (![self readFromURL:contentsURL ofType:typeName error:outError]) return nil;
    self.fileURL = urlOrNil;
    if (![urlOrNil isEqual:contentsURL]) {
        self.autosavedContentsFileURL = contentsURL;
        [self updateChangeCount:NSChangeReadOtherContents];
    }
    return self;
}

@end

NS_ASSUME_NONNULL_END
#endif
