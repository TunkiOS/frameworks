// The constants CloudKit exports, with the values the installed library holds.
#import <CloudKit/CloudKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

NSString *const _Nonnull CKAccountChangedNotification = @"CKAccountChangedNotification";
NSString *const _Nonnull CKCurrentUserDefaultName = @"__defaultOwner__";
NSString *const _Nonnull CKErrorDomain = @"CKErrorDomain";
NSString *const _Nonnull CKErrorRetryAfterKey = @"CKRetryAfter";
NSString *const _Nonnull CKErrorUserDidResetEncryptedDataKey = @"CKUserDidResetEncryptedData";
NSString *const _Nonnull CKOwnerDefaultName = @"__defaultOwner__";
NSString *const _Nonnull CKPartialErrorsByItemIDKey = @"CKPartialErrors";
const NSUInteger CKQueryOperationMaximumResults = 0;
NSString *const _Nonnull CKRecordChangedErrorAncestorRecordKey = @"AncestorRecord";
NSString *const _Nonnull CKRecordChangedErrorClientRecordKey = @"ClientRecord";
NSString *const _Nonnull CKRecordChangedErrorServerRecordKey = @"ServerRecord";
const CKRecordFieldKey _Nonnull CKRecordCreationDateKey = @"___createTime";
const CKRecordFieldKey _Nonnull CKRecordCreatorUserRecordIDKey = @"___createdBy";
const CKRecordFieldKey _Nonnull CKRecordLastModifiedUserRecordIDKey = @"___modifiedBy";
const CKRecordFieldKey _Nonnull CKRecordModificationDateKey = @"___modTime";
NSString *const _Nonnull CKRecordNameZoneWideShare = @"cloudkit.zoneshare";
const CKRecordFieldKey _Nonnull CKRecordParentKey = @"___parent";
const CKRecordFieldKey _Nonnull CKRecordRecordIDKey = @"___recordID";
const CKRecordFieldKey _Nonnull CKRecordShareKey = @"___share";
const CKRecordType _Nonnull CKRecordTypeShare = @"cloudkit.share";
const CKRecordType _Nonnull CKRecordTypeUserRecord = @"Users";
NSString *const _Nonnull CKRecordZoneDefaultName = @"_defaultZone";
const CKRecordFieldKey _Nonnull CKShareThumbnailImageDataKey = @"cloudkit.thumbnailImageData";
const CKRecordFieldKey _Nonnull CKShareTitleKey = @"cloudkit.title";
const CKRecordFieldKey _Nonnull CKShareTypeKey = @"cloudkit.type";
