// CRCopySanitizedPath, called through this project's header. Every check holds for Apple's CrashReporterSupport on macOS 27.0 too.
#import <CrashReporterSupport/CrashReporterSupport.h>
#import <Foundation/Foundation.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

static NSString *sanitized(NSString *path) { return CFBridgingRelease(CRCopySanitizedPath((__bridge CFStringRef)path, 0)); }

int main(void) {
    @autoreleasepool {
        // A path, and what it becomes.
        NSString *pairs[][2] = {
        {@"/Users/someone/Documents/a/b/c/secret.txt", @"/Users/*/Documents/*/*.txt"},
        {@"/Users/someone/Documents/", @"/Users/*/Documents/*"},
        {@"/Users/someone/Movies/x.mov", @"/Users/*/Movies/*.mov"},
        {@"/Users/someone/Public/x.png", @"/Users/*/Public/*.png"},
        {@"/Users/someone/Library", @"/Users/*/Library"},
        {@"/Users/someone/Library/Caches/com.example.app/Cache.db", @"/Users/*/Library/Caches/com.example.app/Cache.db"},
        {@"/Users/someone/Library/Application Support/App", @"/Users/*/Library/Application Support/App"},
        {@"/Users/someone/Library/Frameworks/My.framework/Versions/A/My", @"/Users/*/Library/Frameworks/My.framework/Versions/A/My"},
        {@"/Users/someone/Library/Developer/Xcode/DerivedData/Proj-abc/Build/Products/Debug/My.app/Contents/MacOS/My", @"/Users/*/Library/Developer/Xcode/DerivedData/Proj-abc/Build/Products/Debug/My.app/Contents/MacOS/My"},
        {@"/Users/someone/Desktop/folder/My.app", @"/Users/*/Desktop/*/My.app"},
        {@"/Users/someone/Desktop/folder/My.plugin/Contents/MacOS/My", @"/Users/*/Desktop/*/My.plugin/Contents/MacOS/My"},
        {@"/Users/someone/Desktop/folder/My.appex/Contents/MacOS/My", @"/Users/*/Desktop/*"},
        {@"/Users/someone/Desktop/folder/My.so", @"/Users/*/Desktop/*/*.so"},
        {@"/Users/someone/Desktop/folder/name.", @"/Users/*/Desktop/*/*."},
        {@"/Users/someone/A.app/Contents/PlugIns/B.appex/Contents/MacOS/B", @"/Users/*/A.app/Contents/PlugIns/B.appex/Contents/MacOS/B"},
        {@"/Applications/Folder/file.txt", @"/Applications/Folder/*.txt"},
        {@"/System/Library/x/y/z.txt", @"/System/Library/x/y/z.txt"},
        {@"/Library/Application Support/App/sub/file.db", @"/Library/Application Support/App/*/*.db"},
        {@"/Library/x", @"/Library/x"},
        {@"/usr/bin/x", @"/usr/bin/x"},
        {@"/sbin/x", @"/sbin/x"},
        {@"/etc/hosts", @"/etc/hosts"},
        {@"/private/var/tmp/x.txt", @"/private/var/tmp/*.txt"},
        {@"/private/var/folders/ab/xyz/C/x", @"/private/var/folders/*"},
        {@"/var/folders/ab/xyz/T/tmp.1", @"/var/folders/*/*.1"},
        {@"/tmp", @"/tmp"},
        {@"/Volumes/Disk", @"/Volumes/*"},
        {@"/Volumes/Disk/Folder/x.txt", @"/Volumes/*/*.txt"},
        {@"/dev/null", @"/dev/null"},
        {@"/unknown", @"/unknown"},
        {@"/Users/", @"/Users/*"},
        {@"/Users/Shared/My.app/Contents/MacOS/My", @"/Users/Shared/My.app/Contents/MacOS/My"},
        {@"/Users//someone//x.txt", @"/Users/*/*.txt"},
        {@"Users/someone/Documents/x.txt", @"*/*.txt"},
        {@"x", @"*"},
        {@"./x.txt", @"*/*.txt"},
        {@"~/Documents/x.txt", @"*/*.txt"},
        {@"/Users/someone/Library/Mobile Documents/com~apple~CloudDocs/x.txt", @"/Users/*/Library/Mobile Documents/com~apple~CloudDocs/*.txt"},
        {@"/Users/someone/Applications/x.txt", @"/Users/*/*.txt"},
        {@"/Users/someone/Desktop/My.APP/Contents/MacOS/My", @"/Users/*/Desktop/*"},
        {@"/Users/someone/Desktop/dir/My.app/in/side.txt", @"/Users/*/Desktop/*/My.app/in/side.txt"},
        {@"/Users/someone/Desktop/dir/My.App/in/side.txt", @"/Users/*/Desktop/*/*.txt"},
        {@"/bin/a/b.c", @"/bin/a/b.c"},
        {@"/usr/a/b/c/d.e", @"/usr/a/b/c/d.e"},
        {@"/Applications/Utilities/x.txt", @"/Applications/Utilities/x.txt"},
        {@"/Library/Caches/com.x/sub/y.db", @"/Library/Caches/*/*.db"},
        {@"/Library/Preferences/a/b.plist", @"/Library/Preferences/*/*.plist"},
        {@"/Library/Extensions/a.kext/Contents/x", @"/Library/Extensions/a.kext/Contents/x"},
        {@"/Library/Java/a/b/c.d", @"/Library/Java/a/b/c.d"},
        {@"/Library/Audio/Plug-Ins/Components/X.component/Contents/MacOS/X", @"/Library/Audio/Plug-Ins/Components/X.component/Contents/MacOS/X"},
        {@"/Library/Mobile Documents/a/b/c.d", @"/Library/Mobile Documents/a/*/*.d"},
        {@"/Users/someone/Library/Group Containers/a/b/c/d.e", @"/Users/*/Library/Group Containers/*/*.e"},
        {@"/Users/someone/Library/Logs/a/b/c/d.e", @"/Users/*/Library/Logs/a/*/*.e"},
        {@"/Users/someone/Library/Mobile Documents/a/b/c/d.e", @"/Users/*/Library/Mobile Documents/a/*/*.e"},
        {@"/Users/someone/Library/Fonts/a/b.ttf", @"/Users/*/Library/Fonts/a/b.ttf"},
        {@"/Users/someone/Library/Keychains/a/b.db", @"/Users/*/Library/Keychains/*/*.db"},
        {@"/Users/someone/Library/WebKit/a/b/c.d", @"/Users/*/Library/WebKit/*/*.d"},
        {@"/Users/someone/Library/Python/3.9/lib/x.py", @"/Users/*/Library/Python/3.9/lib/x.py"},
        {@"/Users/someone/Library/Audio/a/b/c.d", @"/Users/*/Library/Audio/a/*/*.d"},
        {@"/Users/someone/Library/QuickLook/a/b.c", @"/Users/*/Library/QuickLook/a/b.c"},
        {@"/Users/someone/Library/Autosave Information/a/b.c", @"/Users/*/Library/Autosave Information/*/*.c"},
        {@"/Users/someone/Library/Spelling/a/b.c", @"/Users/*/Library/Spelling/a/b.c"},
        {@"/Users/someone/Documents/Library/a/b.c", @"/Users/*/Documents/*/*.c"},
        {@"/Users/someone/Applications/My.app", @"/Users/*/My.app"},
        {@"/Users/someone/.config/a/b.c", @"/Users/*/*.c"},
        {@"/Users/Shared/Library/a/b.c", @"/Users/Shared/Library/a/*.c"},
        {@"/Users/.localized", @"/Users/*"},
        {@"/var/log/a/b.log", @"/var/log/*/*.log"},
        {@"/private/var/root/a/b.c", @"/private/var/root/*/*.c"},
        {@"/private/var/containers/Bundle/Application/ABC/My.app/My", @"/private/var/containers/*/My.app/My"},
        {@"/private/tmp/My.framework/My", @"/private/tmp/My.framework/My"},
        {@"/opt/homebrew/Cellar/x/1.0/lib/a.dylib", @"/opt/homebrew/*/*.dylib"},
        {@"/nix/store/a/b.c", @"/nix/*/*.c"},
        {@"/Volumes/Disk/Applications/a/b.c", @"/Volumes/*/*.c"},
        {@"/a.app", @"/a.app"},
        {@"/x/y/z/a.app", @"/x/*/a.app"},
        {@"a/b/c/d.e", @"*/*.e"},
        {@"..", @"*."},
        {@"/.hidden/a.b", @"/.hidden/*.b"},
        {@"/Users/someone/Desktop/a b.c d", @"/Users/*/Desktop/*.c d"},
        {@"/Users/someone/Desktop/My.app/", @"/Users/*/Desktop/My.app/"},
        {@"/Users/someone/Desktop/x.app.bak/y", @"/Users/*/Desktop/*"},
        {@"/Users/a.b/c", @"/Users/*"},
        {@"/Library/Audio/Plug-Ins/a/b.c", @"/Library/Audio/Plug-Ins/a/b.c"},
        {@"/Library/LaunchDaemons/a/b/c.d", @"/Library/LaunchDaemons/a/b/c.d"},
        {@"/opt/local/a", @"/opt/local/a"},
        {@"/private/System/a/b/c.d", @"/private/System/a/b/c.d"},
        {@"/private/var/a/b/c.d", @"/private/var/a/*/*.d"},
        {@"/var/a/b/c.d", @"/var/a/*/*.d"},
        {@"/Library", @"/Library"},
        {@"/Users/someone/Library/", @"/Users/*/Library/"},
        {@"/Users/someone/Library/Application Support/a.b", @"/Users/*/Library/Application Support/a.b"},
        {@"/Users/someone/Documents/a.bundle", @"/Users/*/Documents/a.bundle"},
        {@"/Users/Shared/Applications/a.b", @"/Users/Shared/*/*.b"},
        {@"/Users/someone/Library/Preferences/", @"/Users/*/Library/Preferences/*"},
        {@"/Users/someone/Library/Logs/", @"/Users/*/Library/Logs/"},
        {@"/dev", @"/dev"},
        {@"/Library/a.b", @"/Library/a.b"},
        {@"/x/y..z", @"/x/*.z"},
        {@"///", @"//*"},
        };
        for (size_t index = 0; index < sizeof pairs / sizeof *pairs; index++) {
            NSString *given = sanitized(pairs[index][0]);
            if ([given isEqual:pairs[index][1]]) passed++;
            else { failed++; printf("%s gave %s, not %s\n", pairs[index][0].UTF8String, given.UTF8String, pairs[index][1].UTF8String); }
        }

        CHECK(CRCopySanitizedPath(NULL, 0) == NULL);
        CHECK([sanitized(@"") isEqual:@""] && [sanitized(@"/") isEqual:@"/"]);
        // The result is a new string that the caller owns, and the path given stays as it was.
        NSMutableString *path = [@"/Users/someone/Documents/letter.txt" mutableCopy];
        CFStringRef result = CRCopySanitizedPath((__bridge CFStringRef)path, 0);
        [path setString:@"/changed"];
        CHECK(result && CFGetTypeID(result) == CFStringGetTypeID() && CFEqual(result, CFSTR("/Users/*/Documents/*.txt")));
        if (result) CFRelease(result);
        CHECK([path isEqual:@"/changed"]);
        // A string that isn't a constant, with characters outside ASCII.
        CHECK([sanitized([NSString stringWithFormat:@"/Users/%@/Desktop/%@/%@.txt", @"zoë", @"Ünï cödé", @"файл"]) isEqual:@"/Users/*/Desktop/*/*.txt"]);
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
