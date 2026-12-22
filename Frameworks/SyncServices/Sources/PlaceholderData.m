// The constants SyncServices exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SyncServices/SyncServices.h>
#import <SyncServices/ISyncChange.h>
#import <SyncServices/ISyncClient.h>
#import <SyncServices/ISyncCommon.h>
#import <SyncServices/ISyncConflictPropertyType.h>
#import <SyncServices/ISyncCoreData.h>
#import <SyncServices/ISyncFilter.h>
#import <SyncServices/ISyncManager.h>
#import <SyncServices/ISyncRecordReference.h>
#import <SyncServices/ISyncRecordSnapshot.h>
#import <SyncServices/ISyncSession.h>
#import <SyncServices/ISyncSessionDriver.h>
#import <SyncServices/ISyncUIHelper.h>
#import <SyncServices/SyncServicesErrors.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreData\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const ISyncAvailabilityChangedNotification = @"com.apple.syncservices.ISyncAvailabilityChangedNotification";
NSString *const ISyncChangePropertyActionKey = @"ISyncChangePropertyActionKey";
NSString *const ISyncChangePropertyClear = @"clear";
NSString *const ISyncChangePropertyNameKey = @"ISyncChangePropertyNameKey";
NSString *const ISyncChangePropertySet = @"set";
NSString *const ISyncChangePropertyValueIsDefaultKey = @"ISyncChangePropertyValueIsDefault";
NSString *const ISyncChangePropertyValueKey = @"ISyncChangePropertyValueKey";
NSString *const ISyncClientTypeApplication = @"app";
NSString *const ISyncClientTypeDevice = @"device";
NSString *const ISyncClientTypePeer = @"peer";
NSString *const ISyncClientTypeServer = @"server";
NSString *const ISyncErrorDomain = @"ISyncErrorDomain";
NSString *const ISyncInvalidArgumentsException = @"ISyncInvalidArgumentsException";
NSString *const ISyncInvalidEntityException = @"ISyncInvalidEntityException";
NSString *const ISyncInvalidRecordException = @"ISyncInvalidRecordException";
NSString *const ISyncInvalidRecordIdentifiersKey = @"ISyncInvalidRecordIdentifiersKey";
NSString *const ISyncInvalidRecordReasonsKey = @"ISyncInvalidRecordReasonsKey";
NSString *const ISyncInvalidRecordsKey = @"ISyncInvalidRecordsKey";
NSString *const ISyncInvalidSchemaException = @"ISyncInvalidSchemaException";
NSString *const ISyncRecordEntityNameKey = @"com.apple.syncservices.RecordEntityName";
NSString *const ISyncServerUnavailableException = @"ISyncServerUnavailableException";
NSString *const ISyncSessionCancelledException = @"ISyncSessionCancelledException";
NSString *const ISyncSessionUnavailableException = @"ISyncSessionUnavailableException";
NSString *const ISyncUnsupportedEntityException = @"ISyncUnsupportedEntityException";
