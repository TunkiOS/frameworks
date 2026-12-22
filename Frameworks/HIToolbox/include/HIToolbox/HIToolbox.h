/// Includes every header of the HIToolbox framework.
#ifndef __HITOOLBOX__
#define __HITOOLBOX__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIObject.h>
#include <HIToolbox/HIArchive.h>
#include <HIToolbox/HIGeometry.h>
#include <HIToolbox/HIToolbar.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/HITextUtils.h>
#include <HIToolbox/HIAccessibility.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/Notification.h>
#include <HIToolbox/Drag.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/HITheme.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/Dialogs.h>
#include <HIToolbox/CarbonEventsCore.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/TextServices.h>
#include <HIToolbox/Scrap.h>
#include <HIToolbox/MacTextEditor.h>
#include <HIToolbox/MacHelp.h>
#include <HIToolbox/HIButtonViews.h>
#include <HIToolbox/HIClockView.h>
#include <HIToolbox/HICocoaView.h>
#include <HIToolbox/HIComboBox.h>
#include <HIToolbox/HIContainerViews.h>
#include <HIToolbox/HIDataBrowser.h>
#include <HIToolbox/HIDisclosureViews.h>
#include <HIToolbox/HIImageViews.h>
#include <HIToolbox/HILittleArrows.h>
#include <HIToolbox/HIMenuView.h>
#include <HIToolbox/HIPopupButton.h>
#include <HIToolbox/HIProgressViews.h>
#include <HIToolbox/HIRelevanceBar.h>
#include <HIToolbox/HIScrollView.h>
#include <HIToolbox/HISearchField.h>
#include <HIToolbox/HISegmentedView.h>
#include <HIToolbox/HISeparator.h>
#include <HIToolbox/HISlider.h>
#include <HIToolbox/HITabbedView.h>
#include <HIToolbox/HITextViews.h>
#include <HIToolbox/HIWindowViews.h>
#include <HIToolbox/HITextLengthFilter.h>
#include <HIToolbox/ControlDefinitions.h>
#include <HIToolbox/TranslationExtensions.h>
#include <HIToolbox/Translation.h>
#include <HIToolbox/AEInteraction.h>
#include <HIToolbox/TypeSelect.h>
#include <HIToolbox/MacApplication.h>
#include <HIToolbox/Keyboards.h>
#include <HIToolbox/IBCarbonRuntime.h>
#include <HIToolbox/TextInputSources.h>
#include <HIToolbox/HIToolboxDebugging.h>
#include <HIToolbox/IMKInputSession.h>
#include <HIToolbox/Lists.h>
#include <HIToolbox/TextEdit.h>
#include <HIToolbox/TSMTE.h>
/// The 32-bit API our headers do not carry yet, in 32-bit builds off Apple platforms.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolboxDeclared32.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __cplusplus
}
#endif

#endif /* __HITOOLBOX__ */
