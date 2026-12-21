// The methods documents and document controllers had before documents were
// kept by URL. Each is done with the method that replaced it. The data and
// file methods are the bottom of their chain: the newer methods send them
// only to a subclass that overrides them, so they do not send the newer ones
// back.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

@implementation NSDocument (NSDeprecated)

- (BOOL)shouldRunSavePanelWithAccessoryView { return YES; }

- (BOOL)saveToURL:(NSURL *)url ofType:(NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation error:(NSError **)outError {
    __block NSError *failure = nil;
    [self saveToURL:url ofType:typeName forSaveOperation:saveOperation completionHandler:^(NSError *errorOrNil) { failure = errorOrNil; }];
    if (failure && outError) *outError = failure;
    return failure == nil;
}

- (NSData *)dataRepresentationOfType:(NSString *)type { return nil; }

- (NSDictionary *)fileAttributesToWriteToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType {
    return @{};
}

- (NSString *)fileName { return self.fileURL.path; }

- (void)setFileName:(NSString *)fileName { self.fileURL = fileName ? [NSURL fileURLWithPath:fileName] : nil; }

- (NSFileWrapper *)fileWrapperRepresentationOfType:(NSString *)type {
    NSData *data = [self dataOfType:type error:NULL];
    return data ? [[NSFileWrapper alloc] initRegularFileWithContents:data] : nil;
}

- (id)initWithContentsOfFile:(NSString *)absolutePath ofType:(NSString *)typeName {
    return [self initWithContentsOfURL:[NSURL fileURLWithPath:absolutePath] ofType:typeName error:NULL];
}

- (id)initWithContentsOfURL:(NSURL *)url ofType:(NSString *)typeName {
    return [self initWithContentsOfURL:url ofType:typeName error:NULL];
}

- (BOOL)loadDataRepresentation:(NSData *)data ofType:(NSString *)type { return NO; }

- (BOOL)loadFileWrapperRepresentation:(NSFileWrapper *)wrapper ofType:(NSString *)type {
    if (!wrapper.isRegularFile || !wrapper.regularFileContents) return NO;
    return [self readFromData:wrapper.regularFileContents ofType:type error:NULL];
}

- (void)printShowingPrintPanel:(BOOL)flag {}

- (BOOL)readFromFile:(NSString *)fileName ofType:(NSString *)type {
    NSFileWrapper *wrapper = [[NSFileWrapper alloc] initWithURL:[NSURL fileURLWithPath:fileName] options:NSFileWrapperReadingImmediate error:NULL];
    return wrapper && [self readFromFileWrapper:wrapper ofType:type error:NULL];
}

- (BOOL)readFromURL:(NSURL *)url ofType:(NSString *)type { return [self readFromFile:url.path ofType:type]; }

- (BOOL)revertToSavedFromFile:(NSString *)fileName ofType:(NSString *)type {
    return [self revertToContentsOfURL:[NSURL fileURLWithPath:fileName] ofType:type error:NULL];
}

- (BOOL)revertToSavedFromURL:(NSURL *)url ofType:(NSString *)type { return [self revertToContentsOfURL:url ofType:type error:NULL]; }

- (NSInteger)runModalPageLayoutWithPrintInfo:(NSPrintInfo *)printInfo { return NSModalResponseCancel; }

- (void)saveToFile:(NSString *)fileName saveOperation:(NSSaveOperationType)saveOperation delegate:(id)delegate didSaveSelector:(SEL)didSaveSelector contextInfo:(void *)contextInfo {
    NSString *type = self.fileType ?: [[self class] writableTypes].firstObject;
    [self saveToURL:[NSURL fileURLWithPath:fileName] ofType:type ?: @"" forSaveOperation:saveOperation delegate:delegate didSaveSelector:didSaveSelector contextInfo:contextInfo];
}

- (BOOL)writeToFile:(NSString *)fileName ofType:(NSString *)type {
    NSFileWrapper *wrapper = [self fileWrapperOfType:type error:NULL];
    return wrapper && [wrapper writeToURL:[NSURL fileURLWithPath:fileName] options:NSFileWrapperWritingAtomic originalContentsURL:nil error:NULL];
}

- (BOOL)writeToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName originalFile:(NSString *)fullOriginalDocumentPath saveOperation:(NSSaveOperationType)saveOperationType {
    return [self writeToFile:fullDocumentPath ofType:documentTypeName];
}

- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)type { return [self writeToFile:url.path ofType:type]; }

- (BOOL)writeWithBackupToFile:(NSString *)fullDocumentPath ofType:(NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType {
    return [self writeSafelyToURL:[NSURL fileURLWithPath:fullDocumentPath] ofType:documentTypeName forSaveOperation:saveOperationType error:NULL];
}

@end

static char NSDocumentControllerCreatesUIKey;

@implementation NSDocumentController (NSDeprecated)

- (id)openDocumentWithContentsOfURL:(NSURL *)url display:(BOOL)displayDocument error:(NSError **)outError {
    __block NSDocument *opened = nil;
    __block NSError *failure = nil;
    [self openDocumentWithContentsOfURL:url display:displayDocument completionHandler:^(NSDocument *document, BOOL wasOpen, NSError *error) {
        opened = document;
        failure = error;
    }];
    if (!opened && outError) *outError = failure;
    return opened;
}

- (BOOL)reopenDocumentForURL:(NSURL *)url withContentsOfURL:(NSURL *)contentsURL error:(NSError **)outError {
    __block NSDocument *opened = nil;
    __block NSError *failure = nil;
    [self reopenDocumentForURL:url withContentsOfURL:contentsURL display:YES completionHandler:^(NSDocument *document, BOOL wasOpen, NSError *error) {
        opened = document;
        failure = error;
    }];
    if (!opened && outError) *outError = failure;
    return opened != nil;
}

- (NSArray *)fileExtensionsFromType:(NSString *)typeName {
    for (NSDictionary *entry in [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleDocumentTypes"]) {
        if (![entry isKindOfClass:NSDictionary.class]) continue;
        NSArray *types = entry[@"LSItemContentTypes"];
        if ([entry[@"CFBundleTypeName"] isEqual:typeName] || ([types isKindOfClass:NSArray.class] && [types containsObject:typeName]))
            return entry[@"CFBundleTypeExtensions"] ?: @[];
    }
    return nil;
}

- (NSString *)typeFromFileExtension:(NSString *)fileNameExtensionOrHFSFileType {
    NSString *wanted = fileNameExtensionOrHFSFileType.lowercaseString;
    for (NSDictionary *entry in [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleDocumentTypes"]) {
        if (![entry isKindOfClass:NSDictionary.class]) continue;
        for (NSString *extension in entry[@"CFBundleTypeExtensions"]) {
            if ([extension.lowercaseString isEqual:wanted]) {
                NSArray *types = entry[@"LSItemContentTypes"];
                return [types isKindOfClass:NSArray.class] && types.count ? types.firstObject : entry[@"CFBundleTypeName"];
            }
        }
    }
    return nil;
}

- (id)documentForFileName:(NSString *)fileName { return [self documentForURL:[NSURL fileURLWithPath:fileName]]; }

- (NSArray *)fileNamesFromRunningOpenPanel { return [[self URLsFromRunningOpenPanel] valueForKey:@"path"]; }

- (id)makeDocumentWithContentsOfFile:(NSString *)fileName ofType:(NSString *)type {
    return [self makeDocumentWithContentsOfURL:[NSURL fileURLWithPath:fileName] ofType:type error:NULL];
}

- (id)makeDocumentWithContentsOfURL:(NSURL *)url ofType:(NSString *)type {
    NSString *found = type ?: [self typeForContentsOfURL:url error:NULL];
    return found ? [self makeDocumentWithContentsOfURL:url ofType:found error:NULL] : nil;
}

- (id)makeUntitledDocumentOfType:(NSString *)type { return [self makeUntitledDocumentOfType:type error:NULL]; }

- (id)openDocumentWithContentsOfFile:(NSString *)fileName display:(BOOL)display {
    return [self openDocumentWithContentsOfURL:[NSURL fileURLWithPath:fileName] display:display error:NULL];
}

- (id)openDocumentWithContentsOfURL:(NSURL *)url display:(BOOL)display {
    return [self openDocumentWithContentsOfURL:url display:display error:NULL];
}

- (id)openUntitledDocumentOfType:(NSString *)type display:(BOOL)display {
    NSDocument *document = [self makeUntitledDocumentOfType:type error:NULL];
    if (!document) return nil;
    [self addDocument:document];
    if (display && [self shouldCreateUI]) {
        [document makeWindowControllers];
        [document showWindows];
    }
    return document;
}

- (void)setShouldCreateUI:(BOOL)flag {
    objc_setAssociatedObject(self, &NSDocumentControllerCreatesUIKey, flag ? nil : @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)shouldCreateUI { return objc_getAssociatedObject(self, &NSDocumentControllerCreatesUIKey) == nil; }

@end
#endif
