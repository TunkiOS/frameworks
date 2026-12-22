#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <PrintCore/PMDefinitions.h>
#include <cups/ppd.h>

@class NSView;
@protocol PDEPanel;
@protocol PDEPlugInCallbackProtocol;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_UNAVAILABLE(ios)
@protocol PDEPlugIn <NSObject>
- (nullable instancetype)initWithBundle:(nonnull NSBundle *)theBundle API_UNAVAILABLE(ios);
- (nullable NSArray<id<PDEPanel>> *)PDEPanelsForType:(nonnull NSString *)pdeType withHostInfo:(nonnull id<PDEPlugInCallbackProtocol>)host API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@protocol PDEPanel <NSObject>
- (void)willShow API_UNAVAILABLE(ios);
- (BOOL)shouldHide API_UNAVAILABLE(ios);
- (BOOL)saveValuesAndReturnError:(NSError * _Nullable * _Nullable)error API_UNAVAILABLE(ios);
- (BOOL)restoreValuesAndReturnError:(NSError * _Nullable * _Nullable)error API_UNAVAILABLE(ios);
@optional
- (nullable NSArray<NSString *> *)supportedPPDOptionKeys API_UNAVAILABLE(ios);
@required
- (void)PPDOptionKeyValueDidChange:(nonnull NSString *)option ppdChoice:(nonnull NSString *)choice API_UNAVAILABLE(ios);
- (NSView * _Nullable)panelView API_UNAVAILABLE(ios);
- (nonnull NSString *)panelName API_UNAVAILABLE(ios);
- (nonnull NSString *)panelKind API_UNAVAILABLE(ios);
- (NSDictionary<NSString *,NSString *> * _Nullable)summaryInfo API_UNAVAILABLE(ios);
@optional
- (BOOL)shouldShowHelp API_UNAVAILABLE(ios);
- (BOOL)shouldPrint API_UNAVAILABLE(ios);
- (void)printWindowWillClose:(BOOL)userCanceled API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@protocol PDEPlugInCallbackProtocol
- (nullable PMPrintSession)printSession API_UNAVAILABLE(ios);
- (nullable PMPrintSettings)printSettings API_UNAVAILABLE(ios);
- (nullable PMPageFormat)pageFormat API_UNAVAILABLE(ios);
- (nonnull PMPrinter)PMPrinter API_UNAVAILABLE(ios);
- (nullable struct ppd_file_s *)ppdFile API_UNAVAILABLE(ios);
- (BOOL)willChangePPDOptionKeyValue:(nonnull NSString *)option ppdChoice:(nonnull NSString *)choice API_UNAVAILABLE(ios);
@end

#endif

#ifdef __cplusplus
}
#endif
