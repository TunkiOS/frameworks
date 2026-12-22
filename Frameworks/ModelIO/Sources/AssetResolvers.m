// The resolvers that find the files an asset names (an OBJ file's materials, their images). They are in Objective-C
// because each can answer nil where its header promises a URL.
#import <ModelIO/ModelIO.h>

@implementation MDLRelativeAssetResolver
@synthesize asset = _asset;

- (instancetype)initWithAsset:(MDLAsset *)asset {
    if ((self = [super init])) _asset = asset;
    return self;
}

// QUIRK: the resolver looks for no file. It says it can resolve any name when the asset has a URL and none when it hasn't,
// and joins the name to the asset's directory. Seen on macOS 27.0; pinned by testResolvers in Tests/main.swift.
- (BOOL)canResolveAssetNamed:(NSString *)name {
    return self.asset.URL.path != nil;
}

- (NSURL *)resolveAssetNamed:(NSString *)name {
    if (name.absolutePath) return [NSURL fileURLWithPath:name];
    NSString *path = self.asset.URL.path;
    if (!path) return (id _Nonnull)nil;
    return [NSURL fileURLWithPath:[NSString stringWithFormat:@"%@/%@", path.stringByDeletingLastPathComponent, name]];
}

@end

@implementation MDLPathAssetResolver
@synthesize path = _path;

- (instancetype)initWithPath:(NSString *)path {
    if ((self = [super init])) _path = [path copy];
    return self;
}

// QUIRK: as above, a path resolver can resolve every name, whether or not the file is there. Seen on macOS 27.0; pinned by
// testResolvers in Tests/main.swift.
- (BOOL)canResolveAssetNamed:(NSString *)name {
    return YES;
}

- (NSURL *)resolveAssetNamed:(NSString *)name {
    return [NSURL fileURLWithPath:[NSString stringWithFormat:@"%@/%@", self.path, name]];
}

@end

@implementation MDLBundleAssetResolver {
    id _bundle;
}

// QUIRK: the argument is declared as a path, but the resolver takes an NSBundle, has no path, and says it can resolve no
// name even when it finds the file. Seen on macOS 27.0; pinned by testResolvers in Tests/main.swift. A path works here
// too, as the declaration promises.
- (instancetype)initWithBundle:(NSString *)path {
    if ((self = [super init])) _bundle = path;
    return self;
}

- (NSString *)path {
    return [_bundle isKindOfClass:NSString.class] ? _bundle : (id _Nonnull)nil;
}

- (void)setPath:(NSString *)path {
    _bundle = [path copy];
}

- (BOOL)canResolveAssetNamed:(NSString *)name {
    return NO;
}

- (NSURL *)resolveAssetNamed:(NSString *)name {
    NSBundle *bundle = [_bundle isKindOfClass:NSString.class] ? [NSBundle bundleWithPath:_bundle] : _bundle;
    return (id _Nonnull)[bundle URLForResource:name withExtension:nil];
}

@end
