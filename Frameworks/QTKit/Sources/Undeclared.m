// Exports of the framework that no public header declares. The constants have the values
// observed in the system's framework (macOS 27.0.1).
//
// QUIRK: most of the functions and classes here do nothing: that is what the system's do.
// Their parameters, results and method names were observed by calling them and by listing
// them through the Objective-C runtime, on macOS 27.0.1, and are pinned by
// `Tests/Undeclared.m`. Those that do something are in the Swift files named after them.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

// Constants

QTKIT_EXTERN id const QTAlternates_AlternateTrack;
id const QTAlternates_AlternateTrack = @"QTAlternates_AlternateTrack";
QTKIT_EXTERN id const QTAlternates_FallbackTrack;
id const QTAlternates_FallbackTrack = @"QTAlternates_FallbackTrack";
QTKIT_EXTERN id const QTAlternates_LanguageCodeEncoding_ISO_639_2T;
id const QTAlternates_LanguageCodeEncoding_ISO_639_2T = @"QTAlternates_LanguageCodeEncoding_ISO_639_2T";
QTKIT_EXTERN id const QTAlternates_LanguageCodeEncoding_MacType_LangCode;
id const QTAlternates_LanguageCodeEncoding_MacType_LangCode = @"QTAlternates_LanguageCodeEncoding_MacType_LangCode";
QTKIT_EXTERN id const QTAlternates_LanguageCodeEncoding_RFC_4646;
id const QTAlternates_LanguageCodeEncoding_RFC_4646 = @"QTAlternates_LanguageCodeEncoding_RFC_4646";
QTKIT_EXTERN id const QTAlternates_LanguageCodeNativeEncoding;
id const QTAlternates_LanguageCodeNativeEncoding = @"QTAlternates_LanguageCodeNativeEncoding";
QTKIT_EXTERN id const QTAlternates_QTTrack;
id const QTAlternates_QTTrack = @"QTAlternates_QTTrack";
QTKIT_EXTERN id const QTAlternates_TrackIsAutoExcluded;
id const QTAlternates_TrackIsAutoExcluded = @"QTAlternates_TrackIsAutoExcluded";
QTKIT_EXTERN id const QTCaptureAnyMediaType;
id const QTCaptureAnyMediaType = @"QTCaptureAnyMediaType";
QTKIT_EXTERN id const QTCarbonMoviePasteboardType;
id const QTCarbonMoviePasteboardType = @"CorePasteboardFlavorType 0x6D6F6F76";
QTKIT_EXTERN id const QTCommonMetadataAlbumName;
id const QTCommonMetadataAlbumName = @"albumName";
QTKIT_EXTERN id const QTCommonMetadataArtist;
id const QTCommonMetadataArtist = @"artist";
QTKIT_EXTERN id const QTCommonMetadataArtwork;
id const QTCommonMetadataArtwork = @"artwork";
QTKIT_EXTERN id const QTCommonMetadataAuthor;
id const QTCommonMetadataAuthor = @"author";
QTKIT_EXTERN id const QTCommonMetadataContributor;
id const QTCommonMetadataContributor = @"contributor";
QTKIT_EXTERN id const QTCommonMetadataCopyrights;
id const QTCommonMetadataCopyrights = @"copyrights";
QTKIT_EXTERN id const QTCommonMetadataCreationDate;
id const QTCommonMetadataCreationDate = @"creationDate";
QTKIT_EXTERN id const QTCommonMetadataCreator;
id const QTCommonMetadataCreator = @"creator";
QTKIT_EXTERN id const QTCommonMetadataDescription;
id const QTCommonMetadataDescription = @"description";
QTKIT_EXTERN id const QTCommonMetadataFormat;
id const QTCommonMetadataFormat = @"format";
QTKIT_EXTERN id const QTCommonMetadataIdentifier;
id const QTCommonMetadataIdentifier = @"identifier";
QTKIT_EXTERN id const QTCommonMetadataLanguage;
id const QTCommonMetadataLanguage = @"language";
QTKIT_EXTERN id const QTCommonMetadataLastModifiedDate;
id const QTCommonMetadataLastModifiedDate = @"lastModifiedDate";
QTKIT_EXTERN id const QTCommonMetadataLocation;
id const QTCommonMetadataLocation = @"location";
QTKIT_EXTERN id const QTCommonMetadataPublisher;
id const QTCommonMetadataPublisher = @"publisher";
QTKIT_EXTERN id const QTCommonMetadataRelation;
id const QTCommonMetadataRelation = @"relation";
QTKIT_EXTERN id const QTCommonMetadataSoftware;
id const QTCommonMetadataSoftware = @"software";
QTKIT_EXTERN id const QTCommonMetadataSource;
id const QTCommonMetadataSource = @"source";
QTKIT_EXTERN id const QTCommonMetadataSubject;
id const QTCommonMetadataSubject = @"subject";
QTKIT_EXTERN id const QTCommonMetadataTitle;
id const QTCommonMetadataTitle = @"title";
QTKIT_EXTERN id const QTCommonMetadataType;
id const QTCommonMetadataType = @"type";
QTKIT_EXTERN id const QTExportMovieAnchorURLKey;
id const QTExportMovieAnchorURLKey = nil;
QTKIT_EXTERN id const QTExportMovieDataKey;
id const QTExportMovieDataKey = nil;
QTKIT_EXTERN id const QTExportOptionsAppleM4V1080pHD;
id const QTExportOptionsAppleM4V1080pHD = @"QTExportOptionsAppleM4V1080pHD";
QTKIT_EXTERN id const QTExportOptionsPodCastProducerMasterEncoding;
id const QTExportOptionsPodCastProducerMasterEncoding = @"QTExportOptionsPodCastProducerMasterEncoding";
QTKIT_EXTERN id const QTExportSourceOptionSourceTimeRange;
id const QTExportSourceOptionSourceTimeRange = @"sourceTimeRange";
QTKIT_EXTERN id const QTHUDTimeFormatterComponentDays;
id const QTHUDTimeFormatterComponentDays = @"QTHUDTimeFormatterComponentDays";
QTKIT_EXTERN id const QTHUDTimeFormatterComponentHours;
id const QTHUDTimeFormatterComponentHours = @"QTHUDTimeFormatterComponentHours";
QTKIT_EXTERN id const QTHUDTimeFormatterComponentMinutes;
id const QTHUDTimeFormatterComponentMinutes = @"QTHUDTimeFormatterComponentMinutes";
QTKIT_EXTERN id const QTHUDTimeFormatterComponentSeconds;
id const QTHUDTimeFormatterComponentSeconds = @"QTHUDTimeFormatterComponentSeconds";
QTKIT_EXTERN id const QTImageConsumerFrequencyKey;
id const QTImageConsumerFrequencyKey = @"frequency";
QTKIT_EXTERN id const QTImageConsumerLatencyKey;
id const QTImageConsumerLatencyKey = @"latency";
QTKIT_EXTERN id const QTImageConsumerOpenGLDisplayMaskKey;
id const QTImageConsumerOpenGLDisplayMaskKey = @"openGLDisplayMask";
QTKIT_EXTERN id const QTImageConsumerOutputColorSpaceKey;
id const QTImageConsumerOutputColorSpaceKey = @"colorspace";
QTKIT_EXTERN id const QTImageConsumerPixelBufferAttributesKey;
id const QTImageConsumerPixelBufferAttributesKey = @"pixelBufferAttributes";
QTKIT_EXTERN id const QTImageConsumerTargetDimensionsHeightKey;
id const QTImageConsumerTargetDimensionsHeightKey = @"height";
QTKIT_EXTERN id const QTImageConsumerTargetDimensionsKey;
id const QTImageConsumerTargetDimensionsKey = @"dimensions";
QTKIT_EXTERN id const QTImageConsumerTargetDimensionsWidthKey;
id const QTImageConsumerTargetDimensionsWidthKey = @"width";
QTKIT_EXTERN id const QTKitErrorException;
id const QTKitErrorException = @"QTKitErrorException";
QTKIT_EXTERN id const QTKitErrorValue;
id const QTKitErrorValue = @"QTKitErrorValue";
QTKIT_EXTERN id const QTKitServerDidDieNotification;
id const QTKitServerDidDieNotification = @"QTKitServerDidDieNotification";
QTKIT_EXTERN id const QTKitServerDidDieProcessIDKey;
id const QTKitServerDidDieProcessIDKey = @"QTKitServerDidDieProcessIDKey";
QTKIT_EXTERN id const QTMediaCharacteristicMPEG;
id const QTMediaCharacteristicMPEG = @"mpeg";
QTKIT_EXTERN id const QTMediaLanguageAttribute;
id const QTMediaLanguageAttribute = @"QTMediaLanguageAttribute";
QTKIT_EXTERN id const QTMediaPlayHintsAttribute;
id const QTMediaPlayHintsAttribute = @"QTMediaPlayHintsAttribute";
QTKIT_EXTERN id const QTMediaSubTypeAttribute;
id const QTMediaSubTypeAttribute = @"QTMediaSubTypeAttribute";
QTKIT_EXTERN id const QTMediaTypeInMediaAttribute;
id const QTMediaTypeInMediaAttribute = @"QTMediaTypeInMediaAttribute";
QTKIT_EXTERN id const QTMovieAlbumArtworkData;
id const QTMovieAlbumArtworkData = @"QTMovieAlbumArtworkData";
QTKIT_EXTERN id const QTMovieAlbumArtworkType;
id const QTMovieAlbumArtworkType = @"QTMovieAlbumArtworkType";
QTKIT_EXTERN id const QTMovieAllowDRMContentAttribute;
id const QTMovieAllowDRMContentAttribute = @"QTMovieAllowDRMContentAttribute";
QTKIT_EXTERN id const QTMovieAllowPersistentCacheAttribute;
id const QTMovieAllowPersistentCacheAttribute = @"QTMovieAllowPersistentCacheAttribute";
QTKIT_EXTERN id const QTMovieAudioBalanceAttribute;
id const QTMovieAudioBalanceAttribute = @"QTMovieAudioBalanceAttribute";
QTKIT_EXTERN id const QTMovieAudioBassAttribute;
id const QTMovieAudioBassAttribute = @"QTMovieAudioBassAttribute";
QTKIT_EXTERN id const QTMovieAudioChannelsAttribute;
id const QTMovieAudioChannelsAttribute = @"QTMovieAudioChannelsAttribute";
QTKIT_EXTERN id const QTMovieAudioGainAttribute;
id const QTMovieAudioGainAttribute = @"QTMovieAudioGainAttribute";
QTKIT_EXTERN id const QTMovieAudioIsMutedAttribute;
id const QTMovieAudioIsMutedAttribute = @"QTMovieAudioIsMutedAttribute";
QTKIT_EXTERN id const QTMovieAudioTrebleAttribute;
id const QTMovieAudioTrebleAttribute = @"QTMovieAudioTrebleAttribute";
QTKIT_EXTERN id const QTMovieAvailableRangesAttribute;
id const QTMovieAvailableRangesAttribute = @"QTMovieAvailableRangesAttribute";
QTKIT_EXTERN id const QTMovieAvailableRangesDidChangeNotification;
id const QTMovieAvailableRangesDidChangeNotification = @"QTMovieAvailableRangesDidChangeNotification";
QTKIT_EXTERN id const QTMovieBackgroundColorDidChangeNotification;
id const QTMovieBackgroundColorDidChangeNotification = @"QTMovieBackgroundColorDidChangeNotification";
QTKIT_EXTERN id const QTMovieBalanceDidChangeNotification;
id const QTMovieBalanceDidChangeNotification = @"QTMovieBalanceDidChangeNotification";
QTKIT_EXTERN id const QTMovieBassDidChangeNotification;
id const QTMovieBassDidChangeNotification = @"QTMovieBassDidChangeNotification";
QTKIT_EXTERN id const QTMovieBoxIsOpaqueDidChangeNotification;
id const QTMovieBoxIsOpaqueDidChangeNotification = @"QTMovieBoxIsOpaqueDidChangeNotification";
QTKIT_EXTERN id const QTMovieCanDRMInteractWithUserAttribute;
id const QTMovieCanDRMInteractWithUserAttribute = @"QTMovieCanDRMInteractWithUserAttribute";
QTKIT_EXTERN id const QTMovieChapterEndTime;
id const QTMovieChapterEndTime = @"QTMovieChapterEndTime";
QTKIT_EXTERN id const QTMovieClosedCaptionDidChangeNotification;
id const QTMovieClosedCaptionDidChangeNotification = @"QTMovieClosedCaptionDidChangeNotification";
QTKIT_EXTERN id const QTMovieClosedCaptionNotificationCommandDataParameter;
id const QTMovieClosedCaptionNotificationCommandDataParameter = @"QTMovieClosedCaptionNotificationCommandDataParameter";
QTKIT_EXTERN id const QTMovieClosedCaptionNotificationCommandParameter;
id const QTMovieClosedCaptionNotificationCommandParameter = @"QTMovieClosedCaptionNotificationCommandParameter";
QTKIT_EXTERN id const QTMovieCompositingModeDidChangeNotification;
id const QTMovieCompositingModeDidChangeNotification = @"QTMovieCompositingModeDidChangeNotification";
QTKIT_EXTERN id const QTMovieControllerDidChangeNotification;
id const QTMovieControllerDidChangeNotification = @"QTMovieControllerDidChangeNotification";
QTKIT_EXTERN id const QTMovieDataHandlerSyncReadTimeoutAttribute;
id const QTMovieDataHandlerSyncReadTimeoutAttribute = @"QTMovieDataHandlerSyncReadTimeoutAttribute";
QTKIT_EXTERN id const QTMovieDidSuspendClosedCaptionChangeNotification;
id const QTMovieDidSuspendClosedCaptionChangeNotification = @"QTMovieDidSuspendClosedCaptionChangeNotification";
QTKIT_EXTERN id const QTMovieDidSuspendSubtitleChangeNotification;
id const QTMovieDidSuspendSubtitleChangeNotification = @"QTMovieDidSuspendSubtitleChangeNotification";
QTKIT_EXTERN id const QTMovieDrawsMovieBoxBackgroundColorDidChangeNotification;
id const QTMovieDrawsMovieBoxBackgroundColorDidChangeNotification = @"QTMovieDrawsMovieBoxBackgroundColorDidChangeNotification";
QTKIT_EXTERN id const QTMovieEnableForkedH264DecodingAttribute;
id const QTMovieEnableForkedH264DecodingAttribute = @"QTMovieEnableForkedH264DecodingAttribute";
QTKIT_EXTERN id const QTMovieErrorNotificationParameter;
id const QTMovieErrorNotificationParameter = @"QTMovieErrorNotificationParameter";
QTKIT_EXTERN id const QTMovieExportFlags;
id const QTMovieExportFlags = @"QTMovieExportFlags";
QTKIT_EXTERN id const QTMovieExportHighResolutionAudioFeatures;
id const QTMovieExportHighResolutionAudioFeatures = @"QTMovieExportHighResolutionAudioFeatures";
QTKIT_EXTERN id const QTMovieExportName;
id const QTMovieExportName = @"QTMovieExportName";
QTKIT_EXTERN id const QTMovieExportPresetName;
id const QTMovieExportPresetName = @"QTMovieExportPresetName";
QTKIT_EXTERN id const QTMovieExportSettingsPresetName;
id const QTMovieExportSettingsPresetName = @"QTMovieExportSettingsPresetName";
QTKIT_EXTERN id const QTMovieExportSize;
id const QTMovieExportSize = @"QTMovieExportSize";
QTKIT_EXTERN id const QTMovieExportSubType;
id const QTMovieExportSubType = @"QTMovieExportSubType";
QTKIT_EXTERN id const QTMovieFadeDidChangeNotification;
id const QTMovieFadeDidChangeNotification = @"QTMovieFadeDidChangeNotification";
QTKIT_EXTERN id const QTMovieFieldOfViewAttribute;
id const QTMovieFieldOfViewAttribute = @"QTMovieFieldOfViewAttribute";
QTKIT_EXTERN id const QTMovieFrameImageCloneMovie;
id const QTMovieFrameImageCloneMovie = @"QTMovieFrameImageCloneMovie";
QTKIT_EXTERN id const QTMovieFrameImageForceNoVisualContexts;
id const QTMovieFrameImageForceNoVisualContexts = @"QTMovieFrameImageForceNoVisualContexts";
QTKIT_EXTERN id const QTMovieFrameImageForceVisualContexts;
id const QTMovieFrameImageForceVisualContexts = @"QTMovieFrameImageForceVisualContexts";
QTKIT_EXTERN id const QTMovieFrameImagePegLoopingTimeToDuration;
id const QTMovieFrameImagePegLoopingTimeToDuration = @"QTMovieFrameImagePegLoopingTimeToDuration";
QTKIT_EXTERN id const QTMovieFrameImagePreflightVisualData;
id const QTMovieFrameImagePreflightVisualData = @"QTMovieFrameImagePreflightVisualData";
QTKIT_EXTERN id const QTMovieFrameImagePreviousKeyframeOK;
id const QTMovieFrameImagePreviousKeyframeOK = @"QTMovieFrameImagePreviousKeyframeOK";
QTKIT_EXTERN id const QTMovieFrameImageStopMovie;
id const QTMovieFrameImageStopMovie = @"QTMovieFrameImageStopMovie";
QTKIT_EXTERN id const QTMovieHotspotCountAttribute;
id const QTMovieHotspotCountAttribute = @"QTMovieHotspotCountAttribute";
QTKIT_EXTERN id const QTMovieHotspotsAreVisibleAttribute;
id const QTMovieHotspotsAreVisibleAttribute = @"QTMovieHotspotsAreVisibleAttribute";
QTKIT_EXTERN id const QTMovieIdleImportOKAttribute;
id const QTMovieIdleImportOKAttribute = @"QTMovieIdleImportOKAttribute";
QTKIT_EXTERN id const QTMovieImportSampleDurationAttribute;
id const QTMovieImportSampleDurationAttribute = @"QTMovieImportSampleDurationAttribute";
QTKIT_EXTERN id const QTMovieImportTimeScaleAttribute;
id const QTMovieImportTimeScaleAttribute = @"QTMovieImportTimeScaleAttribute";
QTKIT_EXTERN id const QTMovieInteractivityFeatureGeneral;
id const QTMovieInteractivityFeatureGeneral = @"QTMovieInteractivityFeatureGeneral";
QTKIT_EXTERN id const QTMovieInteractivityFeatureHyperlinks;
id const QTMovieInteractivityFeatureHyperlinks = @"QTMovieInteractivityFeatureHyperlinks";
QTKIT_EXTERN id const QTMovieInteractivityFeatureQTWiredActions;
id const QTMovieInteractivityFeatureQTWiredActions = @"QTMovieInteractivityFeatureQTWiredActions";
QTKIT_EXTERN id const QTMovieInteractivityFeaturesAttribute;
id const QTMovieInteractivityFeaturesAttribute = @"QTMovieInteractivityFeaturesAttribute";
QTKIT_EXTERN id const QTMovieIsDRMAuthorizedAttribute;
id const QTMovieIsDRMAuthorizedAttribute = @"QTMovieIsDRMAuthorizedAttribute";
QTKIT_EXTERN id const QTMovieIsDRMProtectedAttribute;
id const QTMovieIsDRMProtectedAttribute = @"QTMovieIsDRMProtectedAttribute";
QTKIT_EXTERN id const QTMovieIsVRMovieAttribute;
id const QTMovieIsVRMovieAttribute = @"QTMovieIsVRMovieAttribute";
QTKIT_EXTERN id const QTMovieKeyframePlaybackThresholdRateAttribute;
id const QTMovieKeyframePlaybackThresholdRateAttribute = nil;
QTKIT_EXTERN id const QTMovieLimitReadAheadAttribute;
id const QTMovieLimitReadAheadAttribute = nil;
QTKIT_EXTERN id const QTMovieLoadedRangesAttribute;
id const QTMovieLoadedRangesAttribute = @"QTMovieLoadedRangesAttribute";
QTKIT_EXTERN id const QTMovieLoadedRangesDidChangeNotification;
id const QTMovieLoadedRangesDidChangeNotification = @"QTMovieLoadedRangesDidChangeNotification";
QTKIT_EXTERN id const QTMovieMIMETypeAttribute;
id const QTMovieMIMETypeAttribute = @"QTMovieMIMETypeAttribute";
QTKIT_EXTERN id const QTMovieMissingComponentsOptionsComponentsToIgnoreData;
id const QTMovieMissingComponentsOptionsComponentsToIgnoreData = @"ComponentsToIgnore";
QTKIT_EXTERN id const QTMovieMissingComponentsOptionsConsiderAllTracks;
id const QTMovieMissingComponentsOptionsConsiderAllTracks = @"ConsiderAllTracks";
QTKIT_EXTERN id const QTMovieMissingComponentsResultComponentsData;
id const QTMovieMissingComponentsResultComponentsData = @"MissingComponents";
QTKIT_EXTERN id const QTMovieMissingComponentsResultMediaType;
id const QTMovieMissingComponentsResultMediaType = @"MediaType";
QTKIT_EXTERN id const QTMovieMissingComponentsResultTrackID;
id const QTMovieMissingComponentsResultTrackID = @"TrackID";
QTKIT_EXTERN id const QTMovieMovieBoxBackgroundColorDidChangeNotification;
id const QTMovieMovieBoxBackgroundColorDidChangeNotification = @"QTMovieMovieBoxBackgroundColorDidChangeNotification";
QTKIT_EXTERN id const QTMovieMovieStructureAvailableCallbackAttribute;
id const QTMovieMovieStructureAvailableCallbackAttribute = nil;
QTKIT_EXTERN id const QTMovieMutedDidChangeNotification;
id const QTMovieMutedDidChangeNotification = @"QTMovieMutedDidChangeNotification";
QTKIT_EXTERN id const QTMovieNodeCountAttribute;
id const QTMovieNodeCountAttribute = @"QTMovieNodeCountAttribute";
QTKIT_EXTERN id const QTMoviePanAngleAttribute;
id const QTMoviePanAngleAttribute = @"QTMoviePanAngleAttribute";
QTKIT_EXTERN id const QTMoviePanTiltSpeedAttribute;
id const QTMoviePanTiltSpeedAttribute = @"QTMoviePanTiltSpeedAttribute";
QTKIT_EXTERN id const QTMoviePreferredTransformAttribute;
id const QTMoviePreferredTransformAttribute = @"QTMoviePreferredTransformAttribute";
QTKIT_EXTERN id const QTMoviePrerollCompleteNotification;
id const QTMoviePrerollCompleteNotification = @"QTMoviePrerollCompleteNotification";
QTKIT_EXTERN id const QTMoviePreventExternalURLLinksAttribute;
id const QTMoviePreventExternalURLLinksAttribute = @"QTMoviePreventExternalURLLinksAttribute";
QTKIT_EXTERN id const QTMoviePreventRefMoviesAttribute;
id const QTMoviePreventRefMoviesAttribute = @"QTMoviePreventRefMoviesAttribute";
QTKIT_EXTERN id const QTMovieRemoteUIClientAttribute;
id const QTMovieRemoteUIClientAttribute = nil;
QTKIT_EXTERN id const QTMovieSubtitleDidChangeNotification;
id const QTMovieSubtitleDidChangeNotification = @"QTMovieSubtitleDidChangeNotification";
QTKIT_EXTERN id const QTMovieSubtitleNotificationAttributedStringParameter;
id const QTMovieSubtitleNotificationAttributedStringParameter = @"QTMovieSubtitleNotificationAttributedStringParameter";
QTKIT_EXTERN id const QTMovieTiltAngleAttribute;
id const QTMovieTiltAngleAttribute = @"QTMovieTiltAngleAttribute";
QTKIT_EXTERN id const QTMovieTimedMetadataNotification;
id const QTMovieTimedMetadataNotification = @"QTMovieTimedMetadataNotification";
QTKIT_EXTERN id const QTMovieTimedMetadataNotificationDataParameter;
id const QTMovieTimedMetadataNotificationDataParameter = @"QTMovieTimedMetadataNotificationDataParameter";
QTKIT_EXTERN id const QTMovieTimedMetadataNotificationKeyParameter;
id const QTMovieTimedMetadataNotificationKeyParameter = @"QTMovieTimedMetadataNotificationKeyParameter";
QTKIT_EXTERN id const QTMovieTimedMetadataNotificationNamespaceParameter;
id const QTMovieTimedMetadataNotificationNamespaceParameter = @"QTMovieTimedMetadataNotificationNamespaceParameter";
QTKIT_EXTERN id const QTMovieTimedMetadataNotificationParameter;
id const QTMovieTimedMetadataNotificationParameter = @"QTMovieTimedMetadataNotificationParameter";
QTKIT_EXTERN id const QTMovieTrebleDidChangeNotification;
id const QTMovieTrebleDidChangeNotification = @"QTMovieTrebleDidChangeNotification";
QTKIT_EXTERN id const QTMovieUseHardwareVideoDecoderIfAvailableAttribute;
id const QTMovieUseHardwareVideoDecoderIfAvailableAttribute = @"QTMovieUseHardwareVideoDecoderIfAvailableAttribute";
QTKIT_EXTERN id const QTMovieUsesHardwareVideoDecoderAttribute;
id const QTMovieUsesHardwareVideoDecoderAttribute = @"QTMovieUsesHardwareVideoDecoderAttribute";
QTKIT_EXTERN id const QTMovieUsesPreferredLanguageAttribute;
id const QTMovieUsesPreferredLanguageAttribute = @"QTMovieUsesPreferredLanguageAttribute";
QTKIT_EXTERN id const QTMovieVideoProviderQuartzComposerOnlyCurrentPixelBufferDidChangeNotification;
id const QTMovieVideoProviderQuartzComposerOnlyCurrentPixelBufferDidChangeNotification = @"QTMovieVideoProviderQuartzComposerOnlyCurrentPixelBufferDidChangeNotification";
QTKIT_EXTERN id const QTMovieVisualBackgroundColorAttribute;
id const QTMovieVisualBackgroundColorAttribute = @"QTMovieVisualBackgroundColorAttribute";
QTKIT_EXTERN id const QTMovieVisualDrawsMovieBoxBackgroundColorAttribute;
id const QTMovieVisualDrawsMovieBoxBackgroundColorAttribute = @"QTMovieVisualDrawsMovieBoxBackgroundColorAttribute";
QTKIT_EXTERN id const QTMovieVisualMovieBoxBackgroundColorAttribute;
id const QTMovieVisualMovieBoxBackgroundColorAttribute = @"QTMovieVisualMovieBoxBackgroundColorAttribute";
QTKIT_EXTERN id const QTMovieVisualMovieBoxIsOpaqueAttribute;
id const QTMovieVisualMovieBoxIsOpaqueAttribute = @"QTMovieVisualMovieBoxIsOpaqueAttribute";
QTKIT_EXTERN id const QTMovieVolumeMeteringIsEnabledAttribute;
id const QTMovieVolumeMeteringIsEnabledAttribute = @"QTMovieVolumeMeteringIsEnabledAttribute";
QTKIT_EXTERN id const QTMovieVolumePeakLevelsAttribute;
id const QTMovieVolumePeakLevelsAttribute = @"QTMovieVolumePeakLevelsAttribute";
QTKIT_EXTERN id const QTMovieVolumePowerLevelsAttribute;
id const QTMovieVolumePowerLevelsAttribute = @"QTMovieVolumePowerLevelsAttribute";
QTKIT_EXTERN id const QTMovieZoomRateAttribute;
id const QTMovieZoomRateAttribute = @"QTMovieZoomRateAttribute";
QTKIT_EXTERN id const QTPixelBufferCGBitmapInfoKey;
id const QTPixelBufferCGBitmapInfoKey = nil;
QTKIT_EXTERN id const QTSecurityPolicyBlockAllWiredActionsAttribute;
id const QTSecurityPolicyBlockAllWiredActionsAttribute = @"QTSecurityPolicyBlockAllWiredActionsAttribute";
QTKIT_EXTERN id const QTSecurityPolicyNoCrossSiteAttribute;
id const QTSecurityPolicyNoCrossSiteAttribute = @"QTSecurityPolicyNoCrossSiteAttribute";
QTKIT_EXTERN id const QTSecurityPolicyNoLocalToLocalSiteAttribute;
id const QTSecurityPolicyNoLocalToLocalSiteAttribute = @"QTSecurityPolicyNoLocalToLocalSiteAttribute";
QTKIT_EXTERN id const QTSecurityPolicyNoLocalToRemoteSiteAttribute;
id const QTSecurityPolicyNoLocalToRemoteSiteAttribute = @"QTSecurityPolicyNoLocalToRemoteSiteAttribute";
QTKIT_EXTERN id const QTSecurityPolicyNoRemoteToLocalSiteAttribute;
id const QTSecurityPolicyNoRemoteToLocalSiteAttribute = @"QTSecurityPolicyNoRemoteToLocalSiteAttribute";
QTKIT_EXTERN id const QTSecurityPolicySelfContainedAttribute;
id const QTSecurityPolicySelfContainedAttribute = @"QTSecurityPolicySelfContainedAttribute";
QTKIT_EXTERN id const QTSecurityPolicyZonePolicyAttribute;
id const QTSecurityPolicyZonePolicyAttribute = @"QTSecurityPolicyZonePolicyAttribute";
QTKIT_EXTERN id const QTTrackAudioBassAttribute;
id const QTTrackAudioBassAttribute = @"QTTrackAudioBassAttribute";
QTKIT_EXTERN id const QTTrackAudioGainAttribute;
id const QTTrackAudioGainAttribute = @"QTTrackAudioGainAttribute";
QTKIT_EXTERN id const QTTrackAudioIsMutedAttribute;
id const QTTrackAudioIsMutedAttribute = @"QTTrackAudioIsMutedAttribute";
QTKIT_EXTERN id const QTTrackAudioTrebleAttribute;
id const QTTrackAudioTrebleAttribute = @"QTTrackAudioTrebleAttribute";
QTKIT_EXTERN id const QTTrackBalanceAttribute;
id const QTTrackBalanceAttribute = @"QTTrackBalanceAttribute";
QTKIT_EXTERN id const QTTrackBalanceDidChangeNotification;
id const QTTrackBalanceDidChangeNotification = @"QTTrackBalanceDidChangeNotification";
QTKIT_EXTERN id const QTTrackBassDidChangeNotification;
id const QTTrackBassDidChangeNotification = @"QTTrackBassDidChangeNotification";
QTKIT_EXTERN id const QTTrackCanDRMInteractWithUserAttribute;
id const QTTrackCanDRMInteractWithUserAttribute = @"QTTrackCanDRMInteractWithUserAttribute";
QTKIT_EXTERN id const QTTrackChapterlistAttribute;
id const QTTrackChapterlistAttribute = @"QTTrackChapterlistAttribute";
QTKIT_EXTERN id const QTTrackContentsAttribute;
id const QTTrackContentsAttribute = @"QTTrackContentsAttribute";
QTKIT_EXTERN id const QTTrackDeinterlaceVideoAttribute;
id const QTTrackDeinterlaceVideoAttribute = @"QTTrackDeinterlaceVideoAttribute";
QTKIT_EXTERN id const QTTrackHasAudioAttribute;
id const QTTrackHasAudioAttribute = @"QTTrackHasAudioAttribute";
QTKIT_EXTERN id const QTTrackHighQualityVideoAttribute;
id const QTTrackHighQualityVideoAttribute = @"QTTrackHighQualityVideoAttribute";
QTKIT_EXTERN id const QTTrackHrefAttribute;
id const QTTrackHrefAttribute = @"QTTrackHrefAttribute";
QTKIT_EXTERN id const QTTrackIsDRMAuthorizedAttribute;
id const QTTrackIsDRMAuthorizedAttribute = @"QTTrackIsDRMAuthorizedAttribute";
QTKIT_EXTERN id const QTTrackIsDRMProtectedAttribute;
id const QTTrackIsDRMProtectedAttribute = @"QTTrackIsDRMProtectedAttribute";
QTKIT_EXTERN id const QTTrackIsVisualAttribute;
id const QTTrackIsVisualAttribute = @"QTTrackIsVisualAttribute";
QTKIT_EXTERN id const QTTrackLanguageAttribute;
id const QTTrackLanguageAttribute = @"QTTrackLanguageAttribute";
QTKIT_EXTERN id const QTTrackMaskAttribute;
id const QTTrackMaskAttribute = @"QTTrackMaskAttribute";
QTKIT_EXTERN id const QTTrackMatrixAttribute;
id const QTTrackMatrixAttribute = @"QTTrackMatrixAttribute";
QTKIT_EXTERN id const QTTrackMediaSubTypeAttribute;
id const QTTrackMediaSubTypeAttribute = @"QTTrackMediaSubTypeAttribute";
QTKIT_EXTERN id const QTTrackMediaTypeInMediaAttribute;
id const QTTrackMediaTypeInMediaAttribute = @"QTTrackMediaTypeInMediaAttribute";
QTKIT_EXTERN id const QTTrackMutedDidChangeNotification;
id const QTTrackMutedDidChangeNotification = @"QTTrackMutedDidChangeNotification";
QTKIT_EXTERN id const QTTrackNeverPurgeTrackAttribute;
id const QTTrackNeverPurgeTrackAttribute = @"QTTrackNeverPurgeTrackAttribute";
QTKIT_EXTERN id const QTTrackOperationColorAttribute;
id const QTTrackOperationColorAttribute = @"QTTrackOperationColorAttribute";
QTKIT_EXTERN id const QTTrackPositionAttribute;
id const QTTrackPositionAttribute = @"QTTrackPositionAttribute";
QTKIT_EXTERN id const QTTrackPreloadRangeAttribute;
id const QTTrackPreloadRangeAttribute = @"QTTrackPreloadRangeAttribute";
QTKIT_EXTERN id const QTTrackPreloadTrackAttribute;
id const QTTrackPreloadTrackAttribute = @"QTTrackPreloadTrackAttribute";
QTKIT_EXTERN id const QTTrackScaledBoundsAttribute;
id const QTTrackScaledBoundsAttribute = @"QTTrackScaledBoundsAttribute";
QTKIT_EXTERN id const QTTrackSingleFieldVideoAttribute;
id const QTTrackSingleFieldVideoAttribute = @"QTTrackSingleFieldVideoAttribute";
QTKIT_EXTERN id const QTTrackSourceDimensionsAttribute;
id const QTTrackSourceDimensionsAttribute = @"QTTrackSourceDimensionsAttribute";
QTKIT_EXTERN id const QTTrackSourcePositionAttribute;
id const QTTrackSourcePositionAttribute = @"QTTrackSourcePositionAttribute";
QTKIT_EXTERN id const QTTrackTransferModeAttribute;
id const QTTrackTransferModeAttribute = @"QTTrackTransferModeAttribute";
QTKIT_EXTERN id const QTTrackTrebleDidChangeNotification;
id const QTTrackTrebleDidChangeNotification = @"QTTrackTrebleDidChangeNotification";
QTKIT_EXTERN id const QTTrackVolumeDidChangeNotification;
id const QTTrackVolumeDidChangeNotification = @"QTTrackVolumeDidChangeNotification";
QTKIT_EXTERN id const QTUIIsFlippedKey;
id const QTUIIsFlippedKey = @"QTUIIsFlippedKey";
QTKIT_EXTERN id const QTUIIsFocusedKey;
id const QTUIIsFocusedKey = @"QTUIIsFocusedKey";
QTKIT_EXTERN id const QTUIMeasurementBoundsKey;
id const QTUIMeasurementBoundsKey = @"QTUIMeasurementBoundsKey";
QTKIT_EXTERN id const QTUIMeasurementContentBoundsKey;
id const QTUIMeasurementContentBoundsKey = @"QTUIMeasurementContentBoundsKey";
QTKIT_EXTERN id const QTUIMeasurementExtentKey;
id const QTUIMeasurementExtentKey = @"QTUIMeasurementExtentKey";
QTKIT_EXTERN id const QTUIMeasurementGlyphColorKey;
id const QTUIMeasurementGlyphColorKey = @"QTUIMeasurementGlyphColorKey";
QTKIT_EXTERN id const QTUIMeasurementMaximumSizeKey;
id const QTUIMeasurementMaximumSizeKey = @"QTUIMeasurementMaximumSizeKey";
QTKIT_EXTERN id const QTUIMeasurementMinimumSizeKey;
id const QTUIMeasurementMinimumSizeKey = @"QTUIMeasurementMinimumSizeKey";
QTKIT_EXTERN id const QTUIMeasurementNaturalSizeKey;
id const QTUIMeasurementNaturalSizeKey = @"QTUIMeasurementNaturalSizeKey";
QTKIT_EXTERN id const QTUIMeasurementThumbBoundsKey;
id const QTUIMeasurementThumbBoundsKey = @"QTUIMeasurementThumbBoundsKey";
QTKIT_EXTERN id const QTUIMeasurementTrackBoundsKey;
id const QTUIMeasurementTrackBoundsKey = @"QTUIMeasurementTrackBoundsKey";
QTKIT_EXTERN id const QTUISizeKey;
id const QTUISizeKey = @"QTUISizeKey";
QTKIT_EXTERN id const QTUISizeLarge;
id const QTUISizeLarge = @"QTUISizeLarge";
QTKIT_EXTERN id const QTUISizeMini;
id const QTUISizeMini = @"QTUISizeMini";
QTKIT_EXTERN id const QTUISizeRegular;
id const QTUISizeRegular = @"QTUISizeRegular";
QTKIT_EXTERN id const QTUISizeSmall;
id const QTUISizeSmall = @"QTUISizeSmall";
QTKIT_EXTERN id const QTUIStateActive;
id const QTUIStateActive = @"QTUIStateActive";
QTKIT_EXTERN id const QTUIStateDisabled;
id const QTUIStateDisabled = @"QTUIStateDisabled";
QTKIT_EXTERN id const QTUIStateInactive;
id const QTUIStateInactive = @"QTUIStateInactive";
QTKIT_EXTERN id const QTUIStateKey;
id const QTUIStateKey = @"QTUIStateKey";
QTKIT_EXTERN id const QTUIStatePressed;
id const QTUIStatePressed = @"QTUIStatePressed";
QTKIT_EXTERN id const QTUIValueKey;
id const QTUIValueKey = @"QTUIValueKey";
QTKIT_EXTERN id const QTUIVariantKey;
id const QTUIVariantKey = @"QTUIVariantKey";
QTKIT_EXTERN id const QTUIWidgetBackground;
id const QTUIWidgetBackground = @"QTUIWidgetBackground";
QTKIT_EXTERN id const QTUIWidgetBackgroundBorderKey;
id const QTUIWidgetBackgroundBorderKey = @"QTUIWidgetBackgroundBorderKey";
QTKIT_EXTERN id const QTUIWidgetBackgroundCornerRadiusKey;
id const QTUIWidgetBackgroundCornerRadiusKey = @"QTUIWidgetBackgroundCornerRadiusKey";
QTKIT_EXTERN id const QTUIWidgetBackgroundHighlightedFractionKey;
id const QTUIWidgetBackgroundHighlightedFractionKey = @"QTUIWidgetBackgroundHighlightedFractionKey";
QTKIT_EXTERN id const QTUIWidgetButton;
id const QTUIWidgetButton = @"QTUIWidgetButton";
QTKIT_EXTERN id const QTUIWidgetContainer;
id const QTUIWidgetContainer = @"QTUIWidgetContainer";
QTKIT_EXTERN id const QTUIWidgetContainerFillVariant;
id const QTUIWidgetContainerFillVariant = @"QTUIWidgetContainerFillVariant";
QTKIT_EXTERN id const QTUIWidgetContainerOutlineVariant;
id const QTUIWidgetContainerOutlineVariant = @"QTUIWidgetContainerOutlineVariant";
QTKIT_EXTERN id const QTUIWidgetContainerRoundLeftEdgeKey;
id const QTUIWidgetContainerRoundLeftEdgeKey = @"QTUIWidgetContainerRoundLeftEdgeKey";
QTKIT_EXTERN id const QTUIWidgetContainerRoundRightEdgeKey;
id const QTUIWidgetContainerRoundRightEdgeKey = @"QTUIWidgetContainerRoundRightEdgeKey";
QTKIT_EXTERN id const QTUIWidgetImage;
id const QTUIWidgetImage = @"QTUIWidgetImage";
QTKIT_EXTERN id const QTUIWidgetImageHUDVariant;
id const QTUIWidgetImageHUDVariant = @"QTUIWidgetImageHUDVariant";
QTKIT_EXTERN id const QTUIWidgetImageNormalVariant;
id const QTUIWidgetImageNormalVariant = @"QTUIWidgetImageNormalVariant";
QTKIT_EXTERN id const QTUIWidgetImageValueAudioVolumeHighGlyph;
id const QTUIWidgetImageValueAudioVolumeHighGlyph = @"QTUIWidgetImageValueAudioVolumeHighGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueAudioVolumeLowGlyph;
id const QTUIWidgetImageValueAudioVolumeLowGlyph = @"QTUIWidgetImageValueAudioVolumeLowGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueAudioVolumeMediumGlyph;
id const QTUIWidgetImageValueAudioVolumeMediumGlyph = @"QTUIWidgetImageValueAudioVolumeMediumGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueAudioVolumeMutedGlyph;
id const QTUIWidgetImageValueAudioVolumeMutedGlyph = @"QTUIWidgetImageValueAudioVolumeMutedGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueAudioVolumeOffGlyph;
id const QTUIWidgetImageValueAudioVolumeOffGlyph = @"QTUIWidgetImageValueAudioVolumeOffGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueBackwardGlyph;
id const QTUIWidgetImageValueBackwardGlyph = @"QTUIWidgetImageValueBackwardGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueBeginningGlyph;
id const QTUIWidgetImageValueBeginningGlyph = @"QTUIWidgetImageValueBeginningGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueEndGlyph;
id const QTUIWidgetImageValueEndGlyph = @"QTUIWidgetImageValueEndGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueEnterFullscreenGlyph;
id const QTUIWidgetImageValueEnterFullscreenGlyph = @"QTUIWidgetImageValueEnterFullscreenGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueExitFullscreenGlyph;
id const QTUIWidgetImageValueExitFullscreenGlyph = @"QTUIWidgetImageValueExitFullscreenGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueForwardGlyph;
id const QTUIWidgetImageValueForwardGlyph = @"QTUIWidgetImageValueForwardGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueNextGlyph;
id const QTUIWidgetImageValueNextGlyph = @"QTUIWidgetImageValueNextGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValuePauseGlyph;
id const QTUIWidgetImageValuePauseGlyph = @"QTUIWidgetImageValuePauseGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValuePlayGlyph;
id const QTUIWidgetImageValuePlayGlyph = @"QTUIWidgetImageValuePlayGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValuePreviousGlyph;
id const QTUIWidgetImageValuePreviousGlyph = @"QTUIWidgetImageValuePreviousGlyph";
QTKIT_EXTERN id const QTUIWidgetImageValueRetreat30Glyph;
id const QTUIWidgetImageValueRetreat30Glyph = @"QTUIWidgetImageValueRetreat30Glyph";
QTKIT_EXTERN id const QTUIWidgetImageValueStopGlyph;
id const QTUIWidgetImageValueStopGlyph = @"QTUIWidgetImageValueStopGlyph";
QTKIT_EXTERN id const QTUIWidgetKey;
id const QTUIWidgetKey = @"QTUIWidgetKey";
QTKIT_EXTERN id const QTUIWidgetPopUpBackground;
id const QTUIWidgetPopUpBackground = @"QTUIWidgetPopUpBackground";
QTKIT_EXTERN id const QTUIWidgetPopUpBackgroundCornerRadiusKey;
id const QTUIWidgetPopUpBackgroundCornerRadiusKey = @"QTUIWidgetPopUpBackgroundCornerRadiusKey";
QTKIT_EXTERN id const QTUIWidgetSlider;
id const QTUIWidgetSlider = @"QTUIWidgetSlider";
QTKIT_EXTERN id const QTUIWidgetSliderAvailableRangesKey;
id const QTUIWidgetSliderAvailableRangesKey = @"QTUIWidgetSliderAvailableRangesKey";
QTKIT_EXTERN id const QTUIWidgetSliderDrawOutlineKey;
id const QTUIWidgetSliderDrawOutlineKey = @"QTUIWidgetSliderDrawOutlineKey";
QTKIT_EXTERN id const QTUIWidgetSliderHighlightedRangesKey;
id const QTUIWidgetSliderHighlightedRangesKey = @"QTUIWidgetSliderHighlightedRangesKey";
QTKIT_EXTERN id const QTUIWidgetSliderIndicatorOnlyKey;
id const QTUIWidgetSliderIndicatorOnlyKey = @"QTUIWidgetSliderIndicatorOnlyKey";
QTKIT_EXTERN id const QTUIWidgetSliderNoIndicatorKey;
id const QTUIWidgetSliderNoIndicatorKey = @"QTUIWidgetSliderNoIndicatorKey";
QTKIT_EXTERN id const QTUIWidgetSliderOrientationHorizontal;
id const QTUIWidgetSliderOrientationHorizontal = @"QTUIWidgetSliderOrientationHorizontal";
QTKIT_EXTERN id const QTUIWidgetSliderOrientationKey;
id const QTUIWidgetSliderOrientationKey = @"QTUIWidgetSliderOrientationKey";
QTKIT_EXTERN id const QTUIWidgetSliderOrientationVertical;
id const QTUIWidgetSliderOrientationVertical = @"QTUIWidgetSliderOrientationVertical";
QTKIT_EXTERN id const QTUIWidgetSliderRoundLeftEdgeKey;
id const QTUIWidgetSliderRoundLeftEdgeKey = @"QTUIWidgetSliderRoundLeftEdgeKey";
QTKIT_EXTERN id const QTUIWidgetSliderRoundRightEdgeKey;
id const QTUIWidgetSliderRoundRightEdgeKey = @"QTUIWidgetSliderRoundRightEdgeKey";
QTKIT_EXTERN id const QTUIWidgetSliderThumb;
id const QTUIWidgetSliderThumb = @"QTUIWidgetSliderThumb";
QTKIT_EXTERN id const kQTTimeFormatterComponentDays;
id const kQTTimeFormatterComponentDays = @"kQTTimeFormatterComponentDays";
QTKIT_EXTERN id const kQTTimeFormatterComponentHours;
id const kQTTimeFormatterComponentHours = @"kQTTimeFormatterComponentHours";
QTKIT_EXTERN id const kQTTimeFormatterComponentMinutes;
id const kQTTimeFormatterComponentMinutes = @"kQTTimeFormatterComponentMinutes";
QTKIT_EXTERN id const kQTTimeFormatterComponentOrder;
id const kQTTimeFormatterComponentOrder = @"kQTTimeFormatterComponentOrder";
QTKIT_EXTERN id const kQTTimeFormatterComponentOrderBigEndian;
id const kQTTimeFormatterComponentOrderBigEndian = @"kQTTimeFormatterComponentOrderBigEndian";
QTKIT_EXTERN id const kQTTimeFormatterComponentOrderLittleEndian;
id const kQTTimeFormatterComponentOrderLittleEndian = @"kQTTimeFormatterComponentOrderLittleEndian";
QTKIT_EXTERN id const kQTTimeFormatterComponentSeconds;
id const kQTTimeFormatterComponentSeconds = @"kQTTimeFormatterComponentSeconds";
QTKIT_EXTERN id const kQTTimeFormatterComponentSeparator;
id const kQTTimeFormatterComponentSeparator = @"kQTTimeFormatterComponentSeparator";
QTKIT_EXTERN id const kQTTimeFormatterDecimalSeparator;
id const kQTTimeFormatterDecimalSeparator = @"kQTTimeFormatterDecimalSeparator";
QTKIT_EXTERN id const kQTTimeFormatterDigitGroupingSeparator;
id const kQTTimeFormatterDigitGroupingSeparator = @"kQTTimeFormatterDigitGroupingSeparator";
QTKIT_EXTERN id const kQTTimeFormatterMaximumFractionDigits;
id const kQTTimeFormatterMaximumFractionDigits = @"kQTTimeFormatterMaximumFractionDigits";
QTKIT_EXTERN id const kQTTimeFormatterMaximumIntegerDigits;
id const kQTTimeFormatterMaximumIntegerDigits = @"kQTTimeFormatterMaximumIntegerDigits";
QTKIT_EXTERN id const kQTTimeFormatterMinimumFractionDigits;
id const kQTTimeFormatterMinimumFractionDigits = @"kQTTimeFormatterMinimumFractionDigits";
QTKIT_EXTERN id const kQTTimeFormatterMinimumIntegerDigits;
id const kQTTimeFormatterMinimumIntegerDigits = @"kQTTimeFormatterMinimumIntegerDigits";
QTKIT_EXTERN id const kQTTimeFormatterNegativePrefix;
id const kQTTimeFormatterNegativePrefix = @"kQTTimeFormatterNegativePrefix";
QTKIT_EXTERN id const kQTTimeFormatterNegativeSuffix;
id const kQTTimeFormatterNegativeSuffix = @"kQTTimeFormatterNegativeSuffix";
QTKIT_EXTERN id const kQTTimeFormatterNonfiniteSymbol;
id const kQTTimeFormatterNonfiniteSymbol = @"kQTTimeFormatterNonfiniteSymbol";
QTKIT_EXTERN id const kQTTimeFormatterOptionalComponents;
id const kQTTimeFormatterOptionalComponents = @"kQTTimeFormatterOptionalComponents";
QTKIT_EXTERN id const kQTTimeFormatterPositivePrefix;
id const kQTTimeFormatterPositivePrefix = @"kQTTimeFormatterPositivePrefix";
QTKIT_EXTERN id const kQTTimeFormatterPositiveSuffix;
id const kQTTimeFormatterPositiveSuffix = @"kQTTimeFormatterPositiveSuffix";
QTKIT_EXTERN id const kQTTimeFormatterRequiredComponents;
id const kQTTimeFormatterRequiredComponents = @"kQTTimeFormatterRequiredComponents";
QTKIT_EXTERN id const kQTTimeFormatterShowsSignInAllComponents;
id const kQTTimeFormatterShowsSignInAllComponents = @"kQTTimeFormatterShowsSignInAllComponents";
QTKIT_EXTERN id const kQTTimeFormatterUsesDigitGroupingSeparator;
id const kQTTimeFormatterUsesDigitGroupingSeparator = @"kQTTimeFormatterUsesDigitGroupingSeparator";

// Functions

typedef const struct __QTTimeFormatter *QTTimeFormatterRef;

// There are no time formatters: none can be made, and each function answers as it does
// for a formatter that is NULL. A text made by one is always empty.
QTKIT_EXTERN QTTimeFormatterRef QTTimeFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale);
QTTimeFormatterRef QTTimeFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale) { return NULL; }
QTKIT_EXTERN CFTypeID QTTimeFormatterGetTypeID(void);
CFTypeID QTTimeFormatterGetTypeID(void) { return 0; }
QTKIT_EXTERN CFLocaleRef QTTimeFormatterGetLocale(QTTimeFormatterRef formatter);
CFLocaleRef QTTimeFormatterGetLocale(QTTimeFormatterRef formatter) { return NULL; }
QTKIT_EXTERN CFTypeRef QTTimeFormatterCopyProperty(QTTimeFormatterRef formatter, CFStringRef key);
CFTypeRef QTTimeFormatterCopyProperty(QTTimeFormatterRef formatter, CFStringRef key) { return NULL; }
QTKIT_EXTERN void QTTimeFormatterSetProperty(QTTimeFormatterRef formatter, CFStringRef key, CFTypeRef value);
void QTTimeFormatterSetProperty(QTTimeFormatterRef formatter, CFStringRef key, CFTypeRef value) {}
QTKIT_EXTERN CFStringRef QTTimeFormatterCreateStringFromFloatTime(CFAllocatorRef allocator, QTTimeFormatterRef formatter, double time);
CFStringRef QTTimeFormatterCreateStringFromFloatTime(CFAllocatorRef allocator, QTTimeFormatterRef formatter, double time) { return CFSTR(""); }
QTKIT_EXTERN CFStringRef QTTimeFormatterCreateStringFromRationalTime(CFAllocatorRef allocator, QTTimeFormatterRef formatter, SInt64 value, SInt64 scale);
CFStringRef QTTimeFormatterCreateStringFromRationalTime(CFAllocatorRef allocator, QTTimeFormatterRef formatter, SInt64 value, SInt64 scale) { return CFSTR(""); }
// Neither writes anything to what it is given.
QTKIT_EXTERN Boolean QTTimeFormatterGetFloatTimeFromString(QTTimeFormatterRef formatter, CFStringRef string, CFRange *range, double *time);
Boolean QTTimeFormatterGetFloatTimeFromString(QTTimeFormatterRef formatter, CFStringRef string, CFRange *range, double *time) { return false; }
QTKIT_EXTERN Boolean QTTimeFormatterGetRationalTimeFromString(QTTimeFormatterRef formatter, CFStringRef string, CFRange *range, void *time);
Boolean QTTimeFormatterGetRationalTimeFromString(QTTimeFormatterRef formatter, CFStringRef string, CFRange *range, void *time) { return false; }

QTKIT_EXTERN NSError *QTErrorFromOSStatus(OSStatus status);
NSError *QTErrorFromOSStatus(OSStatus status) {
    return status == noErr ? nil : [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil];
}

// The characters of a code, without the zeros it starts with.
QTKIT_EXTERN NSString *QTMediaTypeStringForOSType(OSType type);
NSString *QTMediaTypeStringForOSType(OSType type) {
    NSString *text = QTStringForOSType(type);
    NSUInteger zeros = 0;
    while (zeros < text.length && [text characterAtIndex:zeros] == 0) zeros++;
    return [text substringFromIndex:zeros];
}

// Nothing is translated: a text is its own key.
QTKIT_EXTERN NSString *QTLocalizedStringFromKey(NSString *key);
NSString *QTLocalizedStringFromKey(NSString *key) { return key ?: @""; }
QTKIT_EXTERN NSString *QTLocalizedStringFromTable(NSString *key, NSString *table);
NSString *QTLocalizedStringFromTable(NSString *key, NSString *table) { return key ?: @""; }
QTKIT_EXTERN NSString *QTLocalizedStringFromErrorCode(NSInteger code);
NSString *QTLocalizedStringFromErrorCode(NSInteger code) { return nil; }

QTKIT_EXTERN NSDictionary *QTGetResolvedImageConsumerAttributes(NSArray *attributes);
NSDictionary *QTGetResolvedImageConsumerAttributes(NSArray *attributes) { return @{}; }
QTKIT_EXTERN BOOL QTKitCanUseIOSurface(void);
BOOL QTKitCanUseIOSurface(void) { return NO; }

// Classes nothing can be made of: every way to make one gives nil. They have the superclass
// of the system's, and the instance variables the system's framework exports.

__attribute__((visibility("default"))) @interface QTAudioCompressionOptions : QTCompressionOptions {
@protected
    AudioStreamBasicDescription _asbd;
    NSData *_channelLayout;
    NSData *_magicCookie;
}
@end
@implementation QTAudioCompressionOptions
+ (id)compressionOptionsWithDescription:(NSDictionary *)description { return nil; }
- (id)init { return nil; }
- (id)initWithAudioStreamBasicDescription:(AudioStreamBasicDescription)description channelLayout:(NSData *)layout magicCookie:(NSData *)cookie { return nil; }
@end

__attribute__((visibility("default"))) @interface QTCaptureScreenInput : QTCaptureInput
@end
@implementation QTCaptureScreenInput
- (id)init { return nil; }
- (id)initWithDisplayID:(CGDirectDisplayID)display { return nil; }
@end

__attribute__((visibility("default"))) @interface QTHotspot : NSObject
@end
@implementation QTHotspot
+ (id)hotspotWithProxy:(int)proxy { return nil; }
- (id)init { return nil; }
- (id)initWithProxy:(int)proxy { return nil; }
@end

__attribute__((visibility("default"))) @interface QTHotspotEnumerator : NSEnumerator
@end
@implementation QTHotspotEnumerator
+ (id)hotspotEnumeratorWithNode:(id)node { return nil; }
- (id)init { return nil; }
- (id)initWithNode:(id)node { return nil; }
@end

__attribute__((visibility("default"))) @interface QTMediaKeys : NSObject
@end
@implementation QTMediaKeys
+ (id)mediaKeys { return nil; }
- (id)init { return nil; }
+ (BOOL)boolForType:(NSString *)type defaultValue:(BOOL)value { return NO; }
@end

__attribute__((visibility("default"))) @interface QTMoviePlaybackController : NSObject <NSUserInterfaceValidations, NSCoding>
@end
@implementation QTMoviePlaybackController
- (id)init { return nil; }
- (id)initWithCoder:(NSCoder *)coder { return nil; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item { return NO; }
@end

__attribute__((visibility("default"))) @interface QTMovieUndoOperation : NSObject
@end
@implementation QTMovieUndoOperation
- (id)init { return nil; }
- (id)initWithMovieView:(QTMovieView *)view selector:(SEL)selector operation:(UInt32)operation { return nil; }
@end

__attribute__((visibility("default"))) @interface QTMovieVideoProviderQuartzComposerOnly : NSObject
@end
@implementation QTMovieVideoProviderQuartzComposerOnly
- (id)init { return nil; }
@end

__attribute__((visibility("default"))) @interface QTMutableExportOptions : QTExportOptions
@end
@implementation QTMutableExportOptions
+ (NSString *)_qtrainforestPortNameFromQTTrackType:(NSString *)type { return nil; }
+ (UInt32)_qtrainforestTrackTypeFromQTTrackType:(NSString *)type { return 0; }
- (id)init { return nil; }
@end

__attribute__((visibility("default"))) @interface QTNode : NSObject
@end
@implementation QTNode
+ (id)nodeWithProxy:(int)proxy { return nil; }
- (id)init { return nil; }
- (id)initWithProxy:(int)proxy { return nil; }
@end

__attribute__((visibility("default"))) @interface QTNodeEnumerator : NSEnumerator
@end
@implementation QTNodeEnumerator
+ (id)nodeEnumeratorWithMovie:(QTMovie *)movie { return nil; }
- (id)init { return nil; }
- (id)initWithMovie:(QTMovie *)movie { return nil; }
@end

__attribute__((visibility("default"))) @interface QTPixelBufferConverter : NSObject
@end
@implementation QTPixelBufferConverter
- (id)init { return nil; }
@end

__attribute__((visibility("default"))) @interface QTStream : NSObject
@end
@implementation QTStream
+ (id)streamWithProxy:(int)proxy { return nil; }
- (id)init { return nil; }
- (id)initWithProxy:(int)proxy { return nil; }
@end

__attribute__((visibility("default"))) @interface QTUtilities : NSObject
@end
@implementation QTUtilities
+ (id)qtUtilities { return nil; }
- (id)init { return nil; }
@end

__attribute__((visibility("default"))) @interface QTVideoCompressionOptions : QTCompressionOptions {
@protected
    UInt32 _codecType;
    NSDictionary *_vtCompressionProperties;
    long _sizeMode;
    long _width;
    long _height;
    NSString *_localizedCompressionOptionsSummary;
    NSDictionary *_preferredInputPixelBufferAttributes;
}
@end
@implementation QTVideoCompressionOptions
+ (id)compressionOptionsWithDescription:(NSDictionary *)description { return nil; }
- (id)init { return nil; }
- (id)initWithCodecType:(UInt32)codec sizeMode:(NSInteger)mode width:(NSInteger)width height:(NSInteger)height vtCompressionProperties:(NSDictionary *)properties { return nil; }
@end

// The class of a metadata item's mutable copies. It has nothing of its own.
__attribute__((visibility("default"))) @interface QTMutableMetadataItem : QTMetadataItem
@end
@implementation QTMutableMetadataItem
@end
