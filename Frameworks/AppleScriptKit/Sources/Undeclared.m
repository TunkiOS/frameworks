// Classes AppleScriptKit exports that no public header declares. Old AppleScript Studio plug-ins link to them.
// They only have their names and their places among the other classes, so that the runtime and the linker find them.
#import <AppKit/AppKit.h>
#import <AppKit/NSNibConnector.h>
#import <OSAKit/OSAKit.h>

__asm__(".linker_option \"-framework\", \"OSAKit\"");

// OSAKit exports it, but doesn't declare it.
@interface OSAScriptParser : NSObject
@end

@interface ASKDataSource : NSObject
@end
@implementation ASKDataSource
@end

@interface ASKEventHandlerImplementor : NSObject
@end
@implementation ASKEventHandlerImplementor
@end

@interface ASKEventHandlerRegistry : NSObject
@end
@implementation ASKEventHandlerRegistry
@end

@interface ASKNibObjectInfo : NSObject
@end
@implementation ASKNibObjectInfo
@end

@interface ASKNibObjectInfoManager : NSObject
@end
@implementation ASKNibObjectInfoManager
@end

@interface ASKNibConnector : NSNibConnector
@end
@implementation ASKNibConnector
@end

@interface ASKScript : OSAScript
@end
@implementation ASKScript
@end

@interface ASKScriptParser : OSAScriptParser
@end
@implementation ASKScriptParser
@end

@interface ASKTargetActionEventHandlerImplementor : ASKEventHandlerImplementor
@end
@implementation ASKTargetActionEventHandlerImplementor
@end
