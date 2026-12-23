#import "Archive.h"
#import <bzlib.h>
#import <zlib.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-lz\"");
__asm__(".linker_option \"-lbz2\"");

// A xar archive is a header, a table of contents, which is XML compressed by zlib, and the files one after another. The numbers of the header are
// big-endian: "xar!", the header's size and the version in 16 bits each, the sizes of the table compressed and not in 64, and the kind of checksum.
// https://en.wikipedia.org/wiki/Xar_(archiver)

/// No table of contents and no description of a package is larger.
static const uint64_t largest = 1 << 28;

static uint64_t Number(const uint8_t *bytes, int count) {
    uint64_t number = 0;
    for (int i = 0; i < count; i++) number = number << 8 | bytes[i];
    return number;
}

/// The data that zlib compressed, in its own format or gzip's, if it has the size that is said.
static NSData *Inflate(NSData *data, uint64_t size) {
    if (size > largest || data.length > UINT_MAX) return nil;
    NSMutableData *result = [NSMutableData dataWithLength:size + 1];
    z_stream stream = {.next_in = (Bytef *)data.bytes, .avail_in = (uInt)data.length, .next_out = result.mutableBytes, .avail_out = (uInt)result.length};
    if (inflateInit2(&stream, 15 + 32) != Z_OK) return nil;
    int status = inflate(&stream, Z_FINISH);
    uLong length = stream.total_out;
    inflateEnd(&stream);
    if (status != Z_STREAM_END || length != size) return nil;
    result.length = size;
    return result;
}
static NSData *Unzip(NSData *data, uint64_t size) {
    if (size > largest || data.length > UINT_MAX) return nil;
    NSMutableData *result = [NSMutableData dataWithLength:size + 1];
    unsigned length = (unsigned)result.length;
    if (BZ2_bzBuffToBuffDecompress(result.mutableBytes, &length, (char *)data.bytes, (unsigned)data.length, 0, 0) != BZ_OK || length != size) return nil;
    result.length = size;
    return result;
}

/// Finds one file in the table of contents.
__attribute__((visibility("hidden")))
@interface PKTableReader : NSObject <NSXMLParserDelegate> {
    @package
    NSString *_wanted;
    /// The offset, the length and the size of the file, and how it is encoded, once it is found.
    NSDictionary<NSString *, NSString *> *_found;
    NSMutableArray<NSString *> *_path;
    NSMutableDictionary<NSString *, NSString *> *_file;
    NSMutableString *_text;
}
@end
@implementation PKTableReader
- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)name namespaceURI:(NSString *)uri qualifiedName:(NSString *)qualified
    attributes:(NSDictionary<NSString *, NSString *> *)attributes {
    [_path addObject:name];
    NSString *path = [_path componentsJoinedByString:@"/"];
    if ([path isEqual:@"xar/toc/file"]) _file = [NSMutableDictionary dictionary];
    if ([path isEqual:@"xar/toc/file/data/encoding"]) _file[@"encoding"] = attributes[@"style"];
    _text = [NSMutableString string];
}
- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string { [_text appendString:string]; }
- (void)parser:(NSXMLParser *)parser didEndElement:(NSString *)name namespaceURI:(NSString *)uri qualifiedName:(NSString *)qualified {
    NSString *path = [_path componentsJoinedByString:@"/"];
    [_path removeLastObject];
    if ([@[@"xar/toc/file/name", @"xar/toc/file/data/offset", @"xar/toc/file/data/length", @"xar/toc/file/data/size"] containsObject:path])
        _file[name] = [_text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if ([path isEqual:@"xar/toc/file"] && [_file[@"name"] isEqual:_wanted]) {
        _found = _file;
        [parser abortParsing];
    }
}
@end

NSData *PKArchiveContents(NSURL *url, NSString *name) {
    // A package may be large, and only a little of it is needed.
    NSData *data = [NSData dataWithContentsOfURL:url options:NSDataReadingMappedIfSafe error:NULL];
    const uint8_t *bytes = data.bytes;
    if (data.length < 28 || memcmp(bytes, "xar!", 4) != 0) return nil;
    uint64_t header = Number(bytes + 4, 2), length = Number(bytes + 8, 8), size = Number(bytes + 16, 8);
    if (header < 28 || header > data.length || length > data.length - header) return nil;
    NSData *table = Inflate([data subdataWithRange:NSMakeRange(header, length)], size);
    if (!table) return nil;

    PKTableReader *reader = [PKTableReader new];
    reader->_wanted = name;
    reader->_path = [NSMutableArray array];
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:table];
    parser.delegate = reader;
    [parser parse];
    NSDictionary<NSString *, NSString *> *file = reader->_found;
    if (!file[@"offset"] || !file[@"length"] || !file[@"size"]) return nil;
    uint64_t start = header + length, offset = strtoull(file[@"offset"].UTF8String, NULL, 10), stored = strtoull(file[@"length"].UTF8String, NULL, 10);
    if (offset > data.length - start || stored > data.length - start - offset) return nil;
    NSData *contents = [data subdataWithRange:NSMakeRange(start + offset, stored)];
    NSString *encoding = file[@"encoding"];
    uint64_t whole = strtoull(file[@"size"].UTF8String, NULL, 10);
    if ([encoding isEqual:@"application/x-gzip"] || [encoding isEqual:@"application/zlib"]) return Inflate(contents, whole);
    if ([encoding isEqual:@"application/x-bzip2"]) return Unzip(contents, whole);
    return !encoding || [encoding isEqual:@"application/octet-stream"] ? contents : nil;
}
