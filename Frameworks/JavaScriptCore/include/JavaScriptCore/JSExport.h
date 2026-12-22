#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JavaScriptCore.h>
#ifdef __OBJC__

@protocol JSExport
@end

/// Declares a method that takes arguments under a name of its own in JavaScript. An optional method that nothing implements
/// carries the name.
#define JSExportAs(PropertyName, Selector) \
    @optional Selector __JS_EXPORT_AS__##PropertyName:(id)argument; @required Selector

#endif
