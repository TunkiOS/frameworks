#pragma once
#include <AE/AEPortableTypes.h>
// The types the declarations use come from CarbonCore where it can be found, and else from the system's own
// header for them.
#if !defined(__APPLE__)
// AEPortableTypes.h has declared them.
#elif __has_include(<CarbonCore/CarbonCore.h>)
#include <CarbonCore/CarbonCore.h>
#else
#include <MacTypes.h>
#include <CoreFoundation/CoreFoundation.h>
#endif
#include <AE/AEDataModel.h>
#include <AE/AppleEvents.h>
#include <AE/AEPackObject.h>
#include <AE/AEObjects.h>
#include <AE/AERegistry.h>
#include <AE/AEUserTermTypes.h>
#include <AE/AEHelpers.h>
#include <AE/AEMach.h>
