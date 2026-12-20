#ifndef TUNKI_CARBON_H
#define TUNKI_CARBON_H

#include <CoreServices/CoreServices.h>
#include <ApplicationServices/ApplicationServices.h>
#include <HIToolbox/HIToolbox.h>
#if __has_include(<OpenScripting/OpenScripting.h>)
#include <OpenScripting/OpenScripting.h>
#endif
#if __has_include(<CommonPanels/CommonPanels.h>)
#include <CommonPanels/CommonPanels.h>
#endif
#if __has_include(<SpeechRecognition/SpeechRecognition.h>)
#include <SpeechRecognition/SpeechRecognition.h>
#endif
#if __has_include(<SecurityHI/SecurityHI.h>)
#include <SecurityHI/SecurityHI.h>
#endif
#if __has_include(<Help/Help.h>)
#include <Help/Help.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif
extern double CarbonVersionNumber;
extern const unsigned char CarbonVersionString[];
#ifdef __cplusplus
}
#endif

#endif
