// Classes OSAKit exports that no public header declares. Old AppleScript Studio plug-ins link to them.
// They only have their names and their places among the other classes, so that the runtime and the linker find them.
#import <Foundation/Foundation.h>

@interface OSAScriptElement : NSObject
@end
@implementation OSAScriptElement
@end

@interface OSADictionary : NSObject
@end
@implementation OSADictionary
@end

@interface OSAScriptAssistantDataSource : NSObject
@end
@implementation OSAScriptAssistantDataSource
@end

@interface OSAScriptGenerator : NSObject
@end
@implementation OSAScriptGenerator
@end

@interface OSAScriptParser : NSObject
@end
@implementation OSAScriptParser
@end

@interface OSATerminologyManager : NSObject
@end
@implementation OSATerminologyManager
@end

@interface OSAGlobalElement : OSAScriptElement
@end
@implementation OSAGlobalElement
@end

@interface OSAHandlerElement : OSAScriptElement
@end
@implementation OSAHandlerElement
@end

@interface OSALongCommentElement : OSAScriptElement
@end
@implementation OSALongCommentElement
@end

@interface OSAPropertyElement : OSAScriptElement
@end
@implementation OSAPropertyElement
@end

@interface OSAScriptObjectElement : OSAScriptElement
@end
@implementation OSAScriptObjectElement
@end

@interface OSATextElement : OSAScriptElement
@end
@implementation OSATextElement
@end

@interface OSAEventHandlerElement : OSAHandlerElement
@end
@implementation OSAEventHandlerElement
@end
