import MobileDevicePrivate

// Calls that clients look up by name before they will use a device. Their
// arguments and results are not known, so each takes six words, does nothing,
// and answers with a failure (or null, for those that give back an object).
// Each is replaced by a real implementation, and gets a declaration in the
// headers, once its signature is known.

@c(AMDCopyArrayOfDevicesMatchingQuery)
public func unsupportedAMDCopyArrayOfDevicesMatchingQuery(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceCopyAuthInstallPreflightOptions)
public func unsupportedAMDFUModeDeviceCopyAuthInstallPreflightOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceGetECID)
public func unsupportedAMDFUModeDeviceGetECID(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceGetLocationID)
public func unsupportedAMDFUModeDeviceGetLocationID(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceGetProductType)
public func unsupportedAMDFUModeDeviceGetProductType(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceGetSecurityEpoch)
public func unsupportedAMDFUModeDeviceGetSecurityEpoch(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDFUModeDeviceRequestAbbreviatedSendSync)
public func unsupportedAMDFUModeDeviceRequestAbbreviatedSendSync(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDSecureShutdownNotificationProxy)
public func unsupportedAMDSecureShutdownNotificationProxy(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceActivate)
public func unsupportedAMDeviceActivate(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceActivateWithOptions)
public func unsupportedAMDeviceActivateWithOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceCopyAuthInstallPreflightOptions)
public func unsupportedAMDeviceCopyAuthInstallPreflightOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDeviceCreateActivationInfoWithOptions)
public func unsupportedAMDeviceCreateActivationInfoWithOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDeviceCreateActivationSessionInfo)
public func unsupportedAMDeviceCreateActivationSessionInfo(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDeviceCreateHouseArrestService)
public func unsupportedAMDeviceCreateHouseArrestService(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDeviceEnterRecovery)
public func unsupportedAMDeviceEnterRecovery(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceInstallProvisioningProfile)
public func unsupportedAMDeviceInstallProvisioningProfile(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceLookupApplicationArchives)
public func unsupportedAMDeviceLookupApplicationArchives(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceRequestAbbreviatedSendSync)
public func unsupportedAMDeviceRequestAbbreviatedSendSync(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureArchiveApplication)
public func unsupportedAMDeviceSecureArchiveApplication(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

/// The fifth argument receives what does not match: nothing, as every capability is taken to be there.
@c(AMDeviceSecureCheckCapabilitiesMatch)
public func unsupportedAMDeviceSecureCheckCapabilitiesMatch(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: UnsafeMutablePointer<UnsafeRawPointer?>?, _ f: Int) -> Int {
    e?.pointee = nil
    return 0
}

@c(AMDeviceSecureInstallApplication)
public func unsupportedAMDeviceSecureInstallApplication(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureRemoveApplicationArchive)
public func unsupportedAMDeviceSecureRemoveApplicationArchive(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureRestoreApplication)
public func unsupportedAMDeviceSecureRestoreApplication(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureTransferPath)
public func unsupportedAMDeviceSecureTransferPath(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureUninstallApplication)
public func unsupportedAMDeviceSecureUninstallApplication(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSecureUpgradeApplication)
public func unsupportedAMDeviceSecureUpgradeApplication(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceSetWirelessBuddyFlags)
public func unsupportedAMDeviceSetWirelessBuddyFlags(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceWakeupOperationCreateWithToken)
public func unsupportedAMDeviceWakeupOperationCreateWithToken(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMDeviceWakeupOperationInvalidate)
public func unsupportedAMDeviceWakeupOperationInvalidate(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMDeviceWakeupOperationSchedule)
public func unsupportedAMDeviceWakeupOperationSchedule(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { Int(AMDError.undefined) }

@c(AMRAuthInstallCopyLocalizedStringForServerError)
public func unsupportedAMRAuthInstallCopyLocalizedStringForServerError(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRAuthInstallFinalize)
public func unsupportedAMRAuthInstallFinalize(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRLogv)
public func unsupportedAMRLogv(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceCopyAuthInstallPreflightOptions)
public func unsupportedAMRecoveryModeDeviceCopyAuthInstallPreflightOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceCopyIMEI)
public func unsupportedAMRecoveryModeDeviceCopyIMEI(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceCopySerialNumber)
public func unsupportedAMRecoveryModeDeviceCopySerialNumber(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceGetECID)
public func unsupportedAMRecoveryModeDeviceGetECID(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceGetLocationID)
public func unsupportedAMRecoveryModeDeviceGetLocationID(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceGetProductType)
public func unsupportedAMRecoveryModeDeviceGetProductType(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceGetSecurityEpoch)
public func unsupportedAMRecoveryModeDeviceGetSecurityEpoch(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceReboot)
public func unsupportedAMRecoveryModeDeviceReboot(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceRequestAbbreviatedSendSync)
public func unsupportedAMRecoveryModeDeviceRequestAbbreviatedSendSync(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRecoveryModeDeviceSetAutoBoot)
public func unsupportedAMRecoveryModeDeviceSetAutoBoot(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableCommitStashBagWithManifest)
public func unsupportedAMRestorableCommitStashBagWithManifest(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopyAMDevice)
public func unsupportedAMRestorableDeviceCopyAMDevice(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopyDFUModeDevice)
public func unsupportedAMRestorableDeviceCopyDFUModeDevice(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopyDefaultRestoreOptions)
public func unsupportedAMRestorableDeviceCopyDefaultRestoreOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopyRecoveryModeDevice)
public func unsupportedAMRestorableDeviceCopyRecoveryModeDevice(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopyRestoreModeDevice)
public func unsupportedAMRestorableDeviceCopyRestoreModeDevice(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceCopySerialNumber)
public func unsupportedAMRestorableDeviceCopySerialNumber(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceEnableExtraDFUDevices)
public func unsupportedAMRestorableDeviceEnableExtraDFUDevices(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceGetECID)
public func unsupportedAMRestorableDeviceGetECID(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceGetProductType)
public func unsupportedAMRestorableDeviceGetProductType(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceGetState)
public func unsupportedAMRestorableDeviceGetState(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceRegisterForNotifications)
public func unsupportedAMRestorableDeviceRegisterForNotifications(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceRestore)
public func unsupportedAMRestorableDeviceRestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceSetLogFileURL)
public func unsupportedAMRestorableDeviceSetLogFileURL(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableDeviceUnregisterForNotifications)
public func unsupportedAMRestorableDeviceUnregisterForNotifications(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableGetIdentifyingErrorCode)
public func unsupportedAMRestorableGetIdentifyingErrorCode(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorableSetLogLevel)
public func unsupportedAMRestorableSetLogLevel(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreCreateDefaultOptions)
public func unsupportedAMRestoreCreateDefaultOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreDisableFileLogging)
public func unsupportedAMRestoreDisableFileLogging(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreEnableExtraDFUDevices)
public func unsupportedAMRestoreEnableExtraDFUDevices(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreEnableFileLogging)
public func unsupportedAMRestoreEnableFileLogging(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreModeDeviceCopyEcid)
public func unsupportedAMRestoreModeDeviceCopyEcid(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreModeDeviceCreate)
public func unsupportedAMRestoreModeDeviceCreate(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreModeGetLastFailureLog)
public func unsupportedAMRestoreModeGetLastFailureLog(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorePerformDFURestore)
public func unsupportedAMRestorePerformDFURestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorePerformRecoveryModeRestore)
public func unsupportedAMRestorePerformRecoveryModeRestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestorePerformRestoreModeRestore)
public func unsupportedAMRestorePerformRestoreModeRestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreRegisterForDeviceNotifications)
public func unsupportedAMRestoreRegisterForDeviceNotifications(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMRestoreSetLogLevel)
public func unsupportedAMRestoreSetLogLevel(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSArchiveBackup)
public func unsupportedAMSArchiveBackup(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSBackupWithOptions)
public func unsupportedAMSBackupWithOptions(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSBeginSync)
public func unsupportedAMSBeginSync(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCancelBackupRestore)
public func unsupportedAMSCancelBackupRestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCancelCrashReportCopy)
public func unsupportedAMSCancelCrashReportCopy(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCancelSync)
public func unsupportedAMSCancelSync(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSChangeBackupPassword)
public func unsupportedAMSChangeBackupPassword(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCleanup)
public func unsupportedAMSCleanup(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSClearDataClasses)
public func unsupportedAMSClearDataClasses(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSConnectToCrashReportCopyTarget)
public func unsupportedAMSConnectToCrashReportCopyTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCopyCrashReportPath)
public func unsupportedAMSCopyCrashReportPath(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSCopyCrashReportsFromTarget)
public func unsupportedAMSCopyCrashReportsFromTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSDisconnectFromCrashReportCopyTarget)
public func unsupportedAMSDisconnectFromCrashReportCopyTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSEnableCloudBackup)
public func unsupportedAMSEnableCloudBackup(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSEnableSyncServices)
public func unsupportedAMSEnableSyncServices(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetBackupInfo)
public func unsupportedAMSGetBackupInfo(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetBackupPasswordFromKeychainForTarget)
public func unsupportedAMSGetBackupPasswordFromKeychainForTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetCalendarDayLimit)
public func unsupportedAMSGetCalendarDayLimit(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetClientIdentifierAndDisplayNameForTarget)
public func unsupportedAMSGetClientIdentifierAndDisplayNameForTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetCollectionsForDataClassName)
public func unsupportedAMSGetCollectionsForDataClassName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetCrashReportCopyPreferencesForTarget)
public func unsupportedAMSGetCrashReportCopyPreferencesForTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetNewRecordCalendarName)
public func unsupportedAMSGetNewRecordCalendarName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetNewRecordGroupName)
public func unsupportedAMSGetNewRecordGroupName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetNumberOfCrashReportsToCopy)
public func unsupportedAMSGetNumberOfCrashReportsToCopy(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetNumberOfCrashReportsToSubmit)
public func unsupportedAMSGetNumberOfCrashReportsToSubmit(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSGetSourcesForRestore)
public func unsupportedAMSGetSourcesForRestore(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSInitialize)
public func unsupportedAMSInitialize(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSRegisterClientWithTargetIdentifierAndDisplayName)
public func unsupportedAMSRegisterClientWithTargetIdentifierAndDisplayName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSRestoreWithApplications)
public func unsupportedAMSRestoreWithApplications(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetBackupPasswordInKeychain)
public func unsupportedAMSSetBackupPasswordInKeychain(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetCalendarDayLimit)
public func unsupportedAMSSetCalendarDayLimit(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetCrashReportCopyPreferencesForTarget)
public func unsupportedAMSSetCrashReportCopyPreferencesForTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetDataClassInfoForTarget)
public func unsupportedAMSSetDataClassInfoForTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetFilteredCollectionNamesForDataClassName)
public func unsupportedAMSSetFilteredCollectionNamesForDataClassName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetNewRecordCalendarName)
public func unsupportedAMSSetNewRecordCalendarName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSetNewRecordGroupName)
public func unsupportedAMSSetNewRecordGroupName(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSubmitCrashReportsFromTarget)
public func unsupportedAMSSubmitCrashReportsFromTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSSubmitRestoreLogFromPath)
public func unsupportedAMSSubmitRestoreLogFromPath(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }

@c(AMSUnregisterTarget)
public func unsupportedAMSUnregisterTarget(_ a: Int, _ b: Int, _ c: Int, _ d: Int, _ e: Int, _ f: Int) -> Int { 0 }
