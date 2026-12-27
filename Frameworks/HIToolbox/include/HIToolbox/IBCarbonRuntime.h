/// Loading windows and menus from Interface Builder nib files.
#ifndef __IBCARBONRUNTIME__
#define __IBCARBONRUNTIME__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/ControlDefinitions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// IB carbon runtime values.
enum {
    /// IB carbon runtime: cant find nib file.
    kIBCarbonRuntimeCantFindNibFile = -10960,
    /// IB carbon runtime: object not of requested type.
    kIBCarbonRuntimeObjectNotOfRequestedType = -10961,
    /// IB carbon runtime: cant find object.
    kIBCarbonRuntimeCantFindObject = -10962
};

/// The opaque struct behind an IB nib ref reference.
struct OpaqueIBNibRef;

/// An opaque reference to an IB nib.
typedef struct OpaqueIBNibRef *IBNibRef;

#if !__LP64__
/// Opens a nib of the main bundle, named without its extension.
extern OSStatus CreateNibReference(CFStringRef inNibName, IBNibRef *outNibRef);

/// Opens a nib of a bundle, named without its extension.
extern OSStatus CreateNibReferenceWithCFBundle(CFBundleRef inBundle, CFStringRef inNibName, IBNibRef *outNibRef);

/// Closes a nib; what was made from it stays.
extern void DisposeNibReference(IBNibRef inNibRef);

/// Makes a hidden window, with its controls, from the one a nib has by a name.
extern OSStatus CreateWindowFromNib(IBNibRef inNibRef, CFStringRef inName, WindowRef *outWindow);

/// Makes a menu from the one a nib has by a name.
extern OSStatus CreateMenuFromNib(IBNibRef inNibRef, CFStringRef inName, MenuRef *outMenuRef);

/// Makes a menu bar handle from the menu bar a nib has by a name.
extern OSStatus CreateMenuBarFromNib(IBNibRef inNibRef, CFStringRef inName, Handle *outMenuBar);

/// Puts the menus of the menu bar a nib has by a name in the menu bar.
extern OSStatus SetMenuBarFromNib(IBNibRef inNibRef, CFStringRef inName);
#endif

#ifdef __cplusplus
}
#endif

#endif /* __IBCARBONRUNTIME__ */
