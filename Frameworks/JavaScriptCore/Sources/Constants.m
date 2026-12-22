// The constants JavaScriptCore exports, with the values the installed library holds.
#import <JavaScriptCore/JavaScriptCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Null_unspecified JSPropertyDescriptorConfigurableKey = @"configurable";
NSString *const _Null_unspecified JSPropertyDescriptorEnumerableKey = @"enumerable";
NSString *const _Null_unspecified JSPropertyDescriptorGetKey = @"get";
NSString *const _Null_unspecified JSPropertyDescriptorSetKey = @"set";
NSString *const _Null_unspecified JSPropertyDescriptorValueKey = @"value";
NSString *const _Null_unspecified JSPropertyDescriptorWritableKey = @"writable";
// Version 0, no attributes, and nothing else, as documented.
const JSClassDefinition kJSClassDefinitionEmpty = {0};
