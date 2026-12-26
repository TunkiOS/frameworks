/* All of Foundation. A header that is not in this sysroot is passed over;
 * Sysroot/README.md says which are here. */
#ifndef _SYSROOT_FOUNDATION_H
#define _SYSROOT_FOUNDATION_H

#include <CoreFoundation/CoreFoundation.h>

/* The base: objects, values and memory. */
#include <Foundation/NSObjCRuntime.h>
#include <Foundation/NSZone.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSProxy.h>
#include <Foundation/NSAutoreleasePool.h>
#include <Foundation/NSNull.h>
#include <Foundation/NSRange.h>
#include <Foundation/NSGeometry.h>
#include <Foundation/NSValue.h>
#include <Foundation/NSDecimal.h>
#include <Foundation/NSDecimalNumber.h>
#include <Foundation/NSMethodSignature.h>
#include <Foundation/NSInvocation.h>

/* Errors and exceptions. */
#include <Foundation/NSError.h>
#include <Foundation/FoundationErrors.h>
#include <Foundation/NSException.h>

/* Text. */
#include <Foundation/NSString.h>
#include <Foundation/NSAttributedString.h>
#include <Foundation/NSCharacterSet.h>
#include <Foundation/NSScanner.h>

/* Data and identity. */
#include <Foundation/NSData.h>
#include <Foundation/NSUUID.h>

/* Collections. */
#include <Foundation/NSEnumerator.h>
#include <Foundation/NSArray.h>
#include <Foundation/NSDictionary.h>
#include <Foundation/NSSet.h>
#include <Foundation/NSOrderedSet.h>
#include <Foundation/NSOrderedCollectionChange.h>
#include <Foundation/NSOrderedCollectionDifference.h>
#include <Foundation/NSIndexSet.h>
#include <Foundation/NSIndexPath.h>
#include <Foundation/NSPointerFunctions.h>
#include <Foundation/NSHashTable.h>
#include <Foundation/NSMapTable.h>
#include <Foundation/NSCache.h>

/* Sorting, filtering and properties by name. */
#include <Foundation/NSSortDescriptor.h>
#include <Foundation/NSPredicate.h>
#include <Foundation/NSExpression.h>
#include <Foundation/NSComparisonPredicate.h>
#include <Foundation/NSCompoundPredicate.h>
#include <Foundation/NSKeyValueCoding.h>
#include <Foundation/NSKeyValueObserving.h>

/* Dates and places. */
#include <Foundation/NSDate.h>
#include <Foundation/NSDateInterval.h>
#include <Foundation/NSCalendar.h>
#include <Foundation/NSTimeZone.h>
#include <Foundation/NSLocale.h>

/* Archives and formats. */
#include <Foundation/NSCoder.h>
#include <Foundation/NSArchiver.h>
#include <Foundation/NSKeyedArchiver.h>
#include <Foundation/NSPropertyList.h>
#include <Foundation/NSJSONSerialization.h>

/* Threads, loops and news. */
#include <Foundation/NSLock.h>
#include <Foundation/NSThread.h>
#include <Foundation/NSRunLoop.h>
#include <Foundation/NSTimer.h>
#include <Foundation/NSNotification.h>

/* The headers below may be missing. Bytes and paths. */
#if __has_include(<Foundation/NSByteOrder.h>)
#include <Foundation/NSByteOrder.h>
#endif
#if __has_include(<Foundation/NSPathUtilities.h>)
#include <Foundation/NSPathUtilities.h>
#endif
#if __has_include(<Foundation/NSHFSFileTypes.h>)
#include <Foundation/NSHFSFileTypes.h>
#endif

/* Files, bundles and settings. */
#if __has_include(<Foundation/NSURL.h>)
#include <Foundation/NSURL.h>
#endif
#if __has_include(<Foundation/NSFileManager.h>)
#include <Foundation/NSFileManager.h>
#endif
#if __has_include(<Foundation/NSFileHandle.h>)
#include <Foundation/NSFileHandle.h>
#endif
#if __has_include(<Foundation/NSFileWrapper.h>)
#include <Foundation/NSFileWrapper.h>
#endif
#if __has_include(<Foundation/NSFileVersion.h>)
#include <Foundation/NSFileVersion.h>
#endif
#if __has_include(<Foundation/NSFileCoordinator.h>)
#include <Foundation/NSFileCoordinator.h>
#endif
#if __has_include(<Foundation/NSFilePresenter.h>)
#include <Foundation/NSFilePresenter.h>
#endif
#if __has_include(<Foundation/NSBundle.h>)
#include <Foundation/NSBundle.h>
#endif
#if __has_include(<Foundation/NSUserDefaults.h>)
#include <Foundation/NSUserDefaults.h>
#endif
#if __has_include(<Foundation/NSUbiquitousKeyValueStore.h>)
#include <Foundation/NSUbiquitousKeyValueStore.h>
#endif

/* The network. */
#if __has_include(<Foundation/NSURLError.h>)
#include <Foundation/NSURLError.h>
#endif
#if __has_include(<Foundation/NSURLRequest.h>)
#include <Foundation/NSURLRequest.h>
#endif
#if __has_include(<Foundation/NSURLResponse.h>)
#include <Foundation/NSURLResponse.h>
#endif
#if __has_include(<Foundation/NSURLCache.h>)
#include <Foundation/NSURLCache.h>
#endif
#if __has_include(<Foundation/NSURLCredential.h>)
#include <Foundation/NSURLCredential.h>
#endif
#if __has_include(<Foundation/NSURLCredentialStorage.h>)
#include <Foundation/NSURLCredentialStorage.h>
#endif
#if __has_include(<Foundation/NSURLProtectionSpace.h>)
#include <Foundation/NSURLProtectionSpace.h>
#endif
#if __has_include(<Foundation/NSURLAuthenticationChallenge.h>)
#include <Foundation/NSURLAuthenticationChallenge.h>
#endif
#if __has_include(<Foundation/NSURLProtocol.h>)
#include <Foundation/NSURLProtocol.h>
#endif
#if __has_include(<Foundation/NSURLSession.h>)
#include <Foundation/NSURLSession.h>
#endif
#if __has_include(<Foundation/NSURLConnection.h>)
#include <Foundation/NSURLConnection.h>
#endif
#if __has_include(<Foundation/NSURLDownload.h>)
#include <Foundation/NSURLDownload.h>
#endif
#if __has_include(<Foundation/NSHTTPCookie.h>)
#include <Foundation/NSHTTPCookie.h>
#endif
#if __has_include(<Foundation/NSHTTPCookieStorage.h>)
#include <Foundation/NSHTTPCookieStorage.h>
#endif
#if __has_include(<Foundation/NSHost.h>)
#include <Foundation/NSHost.h>
#endif
#if __has_include(<Foundation/NSNetServices.h>)
#include <Foundation/NSNetServices.h>
#endif

/* Processes, streams and work. */
#if __has_include(<Foundation/NSProcessInfo.h>)
#include <Foundation/NSProcessInfo.h>
#endif
#if __has_include(<Foundation/NSTask.h>)
#include <Foundation/NSTask.h>
#endif
#if __has_include(<Foundation/NSOperation.h>)
#include <Foundation/NSOperation.h>
#endif
#if __has_include(<Foundation/NSProgress.h>)
#include <Foundation/NSProgress.h>
#endif
#if __has_include(<Foundation/NSStream.h>)
#include <Foundation/NSStream.h>
#endif
#if __has_include(<Foundation/NSPort.h>)
#include <Foundation/NSPort.h>
#endif
#if __has_include(<Foundation/NSPortMessage.h>)
#include <Foundation/NSPortMessage.h>
#endif
#if __has_include(<Foundation/NSXPCConnection.h>)
#include <Foundation/NSXPCConnection.h>
#endif
#if __has_include(<Foundation/NSNotificationQueue.h>)
#include <Foundation/NSNotificationQueue.h>
#endif
#if __has_include(<Foundation/NSDistributedNotificationCenter.h>)
#include <Foundation/NSDistributedNotificationCenter.h>
#endif
#if __has_include(<Foundation/NSBackgroundActivityScheduler.h>)
#include <Foundation/NSBackgroundActivityScheduler.h>
#endif
#if __has_include(<Foundation/NSItemProvider.h>)
#include <Foundation/NSItemProvider.h>
#endif
#if __has_include(<Foundation/NSExtensionItem.h>)
#include <Foundation/NSExtensionItem.h>
#endif
#if __has_include(<Foundation/NSExtensionContext.h>)
#include <Foundation/NSExtensionContext.h>
#endif
#if __has_include(<Foundation/NSExtensionRequestHandling.h>)
#include <Foundation/NSExtensionRequestHandling.h>
#endif
#if __has_include(<Foundation/NSUserActivity.h>)
#include <Foundation/NSUserActivity.h>
#endif
#if __has_include(<Foundation/NSUndoManager.h>)
#include <Foundation/NSUndoManager.h>
#endif

/* Text of values, and values of text. */
#if __has_include(<Foundation/NSFormatter.h>)
#include <Foundation/NSFormatter.h>
#endif
#if __has_include(<Foundation/NSNumberFormatter.h>)
#include <Foundation/NSNumberFormatter.h>
#endif
#if __has_include(<Foundation/NSDateFormatter.h>)
#include <Foundation/NSDateFormatter.h>
#endif
#if __has_include(<Foundation/NSISO8601DateFormatter.h>)
#include <Foundation/NSISO8601DateFormatter.h>
#endif
#if __has_include(<Foundation/NSDateIntervalFormatter.h>)
#include <Foundation/NSDateIntervalFormatter.h>
#endif
#if __has_include(<Foundation/NSDateComponentsFormatter.h>)
#include <Foundation/NSDateComponentsFormatter.h>
#endif
#if __has_include(<Foundation/NSRelativeDateTimeFormatter.h>)
#include <Foundation/NSRelativeDateTimeFormatter.h>
#endif
#if __has_include(<Foundation/NSByteCountFormatter.h>)
#include <Foundation/NSByteCountFormatter.h>
#endif
#if __has_include(<Foundation/NSListFormatter.h>)
#include <Foundation/NSListFormatter.h>
#endif
#if __has_include(<Foundation/NSUnit.h>)
#include <Foundation/NSUnit.h>
#endif
#if __has_include(<Foundation/NSMeasurement.h>)
#include <Foundation/NSMeasurement.h>
#endif
#if __has_include(<Foundation/NSMeasurementFormatter.h>)
#include <Foundation/NSMeasurementFormatter.h>
#endif
#if __has_include(<Foundation/NSEnergyFormatter.h>)
#include <Foundation/NSEnergyFormatter.h>
#endif
#if __has_include(<Foundation/NSLengthFormatter.h>)
#include <Foundation/NSLengthFormatter.h>
#endif
#if __has_include(<Foundation/NSMassFormatter.h>)
#include <Foundation/NSMassFormatter.h>
#endif
#if __has_include(<Foundation/NSPersonNameComponents.h>)
#include <Foundation/NSPersonNameComponents.h>
#endif
#if __has_include(<Foundation/NSPersonNameComponentsFormatter.h>)
#include <Foundation/NSPersonNameComponentsFormatter.h>
#endif

/* Language. */
#if __has_include(<Foundation/NSRegularExpression.h>)
#include <Foundation/NSRegularExpression.h>
#endif
#if __has_include(<Foundation/NSTextCheckingResult.h>)
#include <Foundation/NSTextCheckingResult.h>
#endif
#if __has_include(<Foundation/NSOrthography.h>)
#include <Foundation/NSOrthography.h>
#endif
#if __has_include(<Foundation/NSLinguisticTagger.h>)
#include <Foundation/NSLinguisticTagger.h>
#endif
#if __has_include(<Foundation/NSMorphology.h>)
#include <Foundation/NSMorphology.h>
#endif
#if __has_include(<Foundation/NSInflectionRule.h>)
#include <Foundation/NSInflectionRule.h>
#endif
#if __has_include(<Foundation/NSTermOfAddress.h>)
#include <Foundation/NSTermOfAddress.h>
#endif
#if __has_include(<Foundation/NSLocalizedNumberFormatRule.h>)
#include <Foundation/NSLocalizedNumberFormatRule.h>
#endif

/* The rest. */
#if __has_include(<Foundation/NSCalendarDate.h>)
#include <Foundation/NSCalendarDate.h>
#endif
#if __has_include(<Foundation/NSAffineTransform.h>)
#include <Foundation/NSAffineTransform.h>
#endif
#if __has_include(<Foundation/NSPointerArray.h>)
#include <Foundation/NSPointerArray.h>
#endif
#if __has_include(<Foundation/NSValueTransformer.h>)
#include <Foundation/NSValueTransformer.h>
#endif
#if __has_include(<Foundation/NSKeyValueSharedObservers.h>)
#include <Foundation/NSKeyValueSharedObservers.h>
#endif
#if __has_include(<Foundation/NSXMLParser.h>)
#include <Foundation/NSXMLParser.h>
#endif
#if __has_include(<Foundation/NSXMLNode.h>)
#include <Foundation/NSXMLNode.h>
#endif
#if __has_include(<Foundation/NSXMLElement.h>)
#include <Foundation/NSXMLElement.h>
#endif
#if __has_include(<Foundation/NSXMLDocument.h>)
#include <Foundation/NSXMLDocument.h>
#endif
#if __has_include(<Foundation/NSXMLDTD.h>)
#include <Foundation/NSXMLDTD.h>
#endif
#if __has_include(<Foundation/NSXMLDTDNode.h>)
#include <Foundation/NSXMLDTDNode.h>
#endif

/* Scripting: what classes have, and the events and commands of scripts. */
#if __has_include(<Foundation/NSClassDescription.h>)
#include <Foundation/NSClassDescription.h>
#endif
#if __has_include(<Foundation/NSAppleEventDescriptor.h>)
#include <Foundation/NSAppleEventDescriptor.h>
#endif
#if __has_include(<Foundation/NSAppleScript.h>)
#include <Foundation/NSAppleScript.h>
#endif
#if __has_include(<Foundation/NSScriptClassDescription.h>)
#include <Foundation/NSScriptClassDescription.h>
#endif
#if __has_include(<Foundation/NSScriptCommand.h>)
#include <Foundation/NSScriptCommand.h>
#endif
#if __has_include(<Foundation/NSScriptObjectSpecifiers.h>)
#include <Foundation/NSScriptObjectSpecifiers.h>
#endif
#if __has_include(<Foundation/NSScriptStandardSuiteCommands.h>)
#include <Foundation/NSScriptStandardSuiteCommands.h>
#endif

#endif
