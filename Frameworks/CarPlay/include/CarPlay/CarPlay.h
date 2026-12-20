#pragma once
#import <UIKit/UISceneDefinitions.h>

/// The role of a car's application display.
FOUNDATION_EXPORT UISceneSessionRole const CPTemplateApplicationSceneSessionRoleApplication NS_SWIFT_NAME(carTemplateApplication);
/// The role of a car's dashboard display.
FOUNDATION_EXPORT UISceneSessionRole const CPTemplateApplicationDashboardSceneSessionRoleApplication;
/// The role of a car's instrument cluster.
FOUNDATION_EXPORT UISceneSessionRole const CPTemplateApplicationInstrumentClusterSceneSessionRoleApplication;
#import "CPTemplateApplicationScene.h"
#import "CPTemplateApplicationDashboardScene.h"
#import "CPTemplateApplicationInstrumentClusterScene.h"
