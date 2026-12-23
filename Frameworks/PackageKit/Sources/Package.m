#import <PackageKit/PackageKit.h>
#import "Archive.h"

/// Reads the element that describes a package, the first one of its `PackageInfo`.
__attribute__((visibility("hidden")))
@interface PKDescriptionReader : NSObject <NSXMLParserDelegate> {
    @package
    NSDictionary<NSString *, NSString *> *_attributes;
}
@end
@implementation PKDescriptionReader
- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)name namespaceURI:(NSString *)uri qualifiedName:(NSString *)qualified
    attributes:(NSDictionary<NSString *, NSString *> *)attributes {
    if ([name isEqual:@"pkg-info"]) _attributes = attributes;
    [parser abortParsing];
}
@end

@implementation PKPackage

+ (PKPackage *)packageWithURL:(NSURL *)url {
    NSData *info = url.isFileURL ? PKArchiveContents(url, @"PackageInfo") : nil;
    if (!info) return nil;
    PKDescriptionReader *reader = [PKDescriptionReader new];
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:info];
    parser.delegate = reader;
    [parser parse];
    NSString *identifier = reader->_attributes[@"identifier"];
    if (!identifier) return nil;
    PKPackage *package = [self new];
    package->_fileURL = [url copy];
    package->_packageIdentifier = identifier;
    package->_packageVersion = reader->_attributes[@"version"] ?: @"0";
    return package;
}
+ (PKPackage *)packageWithPath:(NSString *)path { return path ? [self packageWithURL:[NSURL fileURLWithPath:path]] : nil; }
// QUIRK: every file may be a package, even one that isn't there. Observed on macOS 27.0, and pinned by the public tests ("no package").
+ (BOOL)canInitWithURL:(NSURL *)url { return YES; }

- (NSString *)packageType { return @"PKPackageTypeLeopard"; }
- (void)enumerateBundleComponentsUsingBlock:(void (^)(id, BOOL *))block {}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (NSString *)description {
    return [NSString stringWithFormat:@"%@ <id=%@, version=%@, url=%@>", self.class, _packageIdentifier, _packageVersion, _fileURL];
}

@end

@implementation PKReceipt
+ (instancetype)receiptWithIdentifier:(NSString *)identifier volume:(NSString *)volume { return nil; }
+ (NSArray<PKReceipt *> *)receiptsOnVolumeAtPath:(NSString *)path { return @[]; }
+ (NSArray<PKReceipt *> *)receiptsOnVolumeAtPath:(NSString *)path matchingPackageIdentifier:(NSString *)identifier { return @[]; }
@end
