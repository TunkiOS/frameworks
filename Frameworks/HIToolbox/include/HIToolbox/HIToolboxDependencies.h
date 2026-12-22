/// The lower layers every HIToolbox header builds on.
///
/// On Apple platforms they are the SDK's own Core Services and Application
/// Services. Elsewhere they are Core Foundation (swift-corelibs-foundation),
/// this repository's Core Graphics, and HIToolboxPortableTypes.h, which
/// declares the few types of the other lower frameworks that HIToolbox's
/// declarations name, until those frameworks exist here.
#ifndef __HITOOLBOXDEPENDENCIES__
#define __HITOOLBOXDEPENDENCIES__

#if defined(__APPLE__)
#include <AvailabilityMacros.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>
#include <ApplicationServices/ApplicationServices.h>
#else
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#endif
#include <HIToolbox/HIToolboxPortableTypes.h>

#endif /* __HITOOLBOXDEPENDENCIES__ */
