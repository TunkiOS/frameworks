#pragma once
#include <os/availability.h>
#include <CoreServices/CoreServices.h>
#include <DiscRecording/DRCoreBurn.h>
#include <DiscRecording/DRCoreCDText.h>
#include <DiscRecording/DRCoreErase.h>
#include <DiscRecording/DRCoreErrors.h>
#include <DiscRecording/DRCoreNotifications.h>
#include <DiscRecording/DRCoreStatus.h>
#include <DiscRecording/DRContentFolder.h>
#include <DiscRecording/DRContentFile.h>
#include <DiscRecording/DRContentProperties.h>
#include <DiscRecording/DRContentTrack.h>
#ifdef __OBJC__
#include <DiscRecording/DRBurn.h>
#include <DiscRecording/DRBurn_ContentSupport.h>
#include <DiscRecording/DRCDText.h>
#include <DiscRecording/DRDevice.h>
#include <DiscRecording/DRErase.h>
#include <DiscRecording/DRFile.h>
#include <DiscRecording/DRFolder.h>
#include <DiscRecording/DRFSObject.h>
#include <DiscRecording/DRMSF.h>
#include <DiscRecording/DRMSFFormatter.h>
#include <DiscRecording/DRNotificationCenter.h>
#include <DiscRecording/DRStatus.h>
#include <DiscRecording/DRTrack.h>
#include <DiscRecording/DRTrack_ContentSupport.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

NumVersion DRGetVersion(void);

#ifdef __cplusplus
}
#endif
