#import <Foundation/Foundation.h>

@class UIPrinterPickerController;

NS_ASSUME_NONNULL_BEGIN

/// The block called when a printer picker ends: whether a printer was chosen, and the error if it failed.
typedef void (^UIPrinterPickerCompletionHandler)(UIPrinterPickerController *printerPickerController, BOOL userDidSelect, NSError * __nullable error) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPrinterPickerController.CompletionHandler);

NS_ASSUME_NONNULL_END
