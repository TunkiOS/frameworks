#import "Bridge.h"

@implementation BADownload {
    NSString *_group;
}

- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request essential:(BOOL)essential fileSize:(NSUInteger)fileSize
                             group:(NSString *)group priority:(BADownloaderPriority)priority {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _uniqueIdentifier = NSUUID.UUID.UUIDString;
        _request = [request copy];
        _isEssential = essential;
        _fileSize = fileSize;
        _group = [group copy];
        _priority = MIN(MAX(priority, BADownloaderPriorityMin), BADownloaderPriorityMax);
    }
    return self;
}

/// A copy stands for the same download.
- (id)copyWithZone:(NSZone *)zone { return [self copyAsEssential:_isEssential]; }
- (instancetype)copyAsNonEssential { return [self copyAsEssential:NO]; }
- (instancetype)copyAsEssential:(BOOL)isEssential {
    BADownload *copy = [[self.class alloc] initWithIdentifier:_identifier request:_request essential:isEssential fileSize:_fileSize group:_group priority:_priority];
    copy->_uniqueIdentifier = _uniqueIdentifier;
    copy.state = self.state;
    return copy;
}

- (BOOL)isEqual:(id)object { return [object isKindOfClass:BADownload.class] && [_uniqueIdentifier isEqualToString:((BADownload *)object).uniqueIdentifier]; }
- (NSUInteger)hash { return _uniqueIdentifier.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p identifier=%@ state=%ld>", self.class, self, _identifier, (long)self.state]; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_uniqueIdentifier forKey:@"uniqueIdentifier"];
    [coder encodeObject:_request forKey:@"request"];
    [coder encodeObject:_group forKey:@"group"];
    [coder encodeBool:_isEssential forKey:@"isEssential"];
    [coder encodeInteger:(NSInteger)_fileSize forKey:@"fileSize"];
    [coder encodeInteger:_priority forKey:@"priority"];
    [coder encodeInteger:self.state forKey:@"state"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *identifier = [coder decodeObjectOfClass:NSString.class forKey:@"identifier"];
    NSString *uniqueIdentifier = [coder decodeObjectOfClass:NSString.class forKey:@"uniqueIdentifier"];
    if (!identifier || !uniqueIdentifier) return nil;
    self = [self initWithIdentifier:identifier
                            request:[coder decodeObjectOfClass:NSURLRequest.class forKey:@"request"]
                          essential:[coder decodeBoolForKey:@"isEssential"]
                           fileSize:(NSUInteger)[coder decodeIntegerForKey:@"fileSize"]
                              group:[coder decodeObjectOfClass:NSString.class forKey:@"group"]
                           priority:[coder decodeIntegerForKey:@"priority"]];
    if (!self) return nil;
    _uniqueIdentifier = [uniqueIdentifier copy];
    _state = [coder decodeIntegerForKey:@"state"];
    return self;
}
@end

@implementation BAURLDownload
- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request essential:(BOOL)essential fileSize:(NSUInteger)fileSize
        applicationGroupIdentifier:(NSString *)applicationGroupIdentifier priority:(BADownloaderPriority)priority {
    return [super initWithIdentifier:identifier request:request essential:essential fileSize:fileSize group:applicationGroupIdentifier priority:priority];
}
- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request fileSize:(NSUInteger)fileSize
        applicationGroupIdentifier:(NSString *)applicationGroupIdentifier {
    return [self initWithIdentifier:identifier request:request essential:NO fileSize:fileSize applicationGroupIdentifier:applicationGroupIdentifier priority:BADownloaderPriorityDefault];
}
- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request applicationGroupIdentifier:(NSString *)applicationGroupIdentifier {
    return [self initWithIdentifier:identifier request:request fileSize:0 applicationGroupIdentifier:applicationGroupIdentifier];
}
- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request applicationGroupIdentifier:(NSString *)applicationGroupIdentifier
                          priority:(BADownloaderPriority)priority {
    return [self initWithIdentifier:identifier request:request essential:NO fileSize:0 applicationGroupIdentifier:applicationGroupIdentifier priority:priority];
}
@end

@implementation BAAppExtensionInfo
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_restrictedDownloadSizeRemaining forKey:@"restrictedDownloadSizeRemaining"];
    [coder encodeObject:_restrictedEssentialDownloadSizeRemaining forKey:@"restrictedEssentialDownloadSizeRemaining"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _restrictedDownloadSizeRemaining = [coder decodeObjectOfClass:NSNumber.class forKey:@"restrictedDownloadSizeRemaining"];
        _restrictedEssentialDownloadSizeRemaining = [coder decodeObjectOfClass:NSNumber.class forKey:@"restrictedEssentialDownloadSizeRemaining"];
    }
    return self;
}
@end
