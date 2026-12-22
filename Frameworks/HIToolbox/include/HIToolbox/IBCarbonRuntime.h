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

#ifdef __cplusplus
}
#endif

#endif /* __IBCARBONRUNTIME__ */
