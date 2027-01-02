import Foundation

if CommandLine.arguments.contains(turnedDirectionArgument) {
    MainActor.assumeIsolated { runTurnedWritingDirectionTests() }
    exit(failures == 0 ? 0 : 1)
}
if CommandLine.arguments.contains(classCreationArgument) {
    makeRecordedClasses()
    exit(failures == 0 ? 0 : 1)
}
runLoadedImageTests("at the start")
runResponderTests()
runEventTests()
runTouchTests()
runViewTests()
runWindowTests()
runColorTests()
runAppTests()
runControllerTests()
runGestureTests()
runGestureTests2()
runContainerTests()
runDrawingTests()
runImageTests()
runBezierPathTests()
runGeometryTests()
runCoreImageTests()
runControlTests()
runValueControlTests()
runButtonTests()
runScrollViewTests()
runTableViewTests()
runCollectionViewTests()
runDiffableTests()
runSegmentedControlTests()
runDatePickerTests()
runPickerViewTests()
runViewCoreTests()
runBarTests()
runSearchSplitTabTests()
runTraitTests()
runImageFileTests()
runSceneTests()
runAppValueTests()
runWebViewTests()
runImageViewTests()
runAlertTests()
runPasteboardTests()
MainActor.assumeIsolated { runPasteboardKindTests() }
runNibTests()
runOverlayTests()
runTextTests()
runFontBridgingTests()
runTextKitTests()
MainActor.assumeIsolated { runTextBlockLayoutTests() }
runLayoutDelegateTests()
runTextKit2PlacementTests()
MainActor.assumeIsolated { runStringLineTests() }
MainActor.assumeIsolated { runWritingDirectionTests() }
MainActor.assumeIsolated { runTurnedLineTests() }
MainActor.assumeIsolated { runSearchTokenChipTests() }
runTextFieldTests()
runPageControlTests()
runPageControlTapTests()
runRefreshControlTests()
runRefreshControlPullTests()
runMenuTests()
runControlTintTests()
runTintPropagationTests()
runViewArchivingTests()
runPageControlProgressTests()
runSliderTrackTests()
runCalendarViewTests()
runButtonContentTests()
runControlArchivingTests()
runSegmentedAppearanceTests()
runAccessibilityTests()
runRegionTests()
runDynamicsTests()
runMotionTests()
runUpdateLinkTests()
runPrintTests()
runControllerPreferenceTests()
runControllerArchivingTests()
runPresentationKindTests()
runLegacyAlertTests()
runSystemControllerTests()
runPageViewControllerTests()
runDocumentTests()
runSystemPickerTests()
runDocumentControllerTests()
runControllerServiceTests()
runArrangementTests()
if #available(iOS 26.1, macCatalyst 26.1, *) {
    runVisualEffectTests()
    MainActor.assumeIsolated { runEffectDrawingTests() }
}
if #available(iOS 26.0, macCatalyst 26.0, *) {
    runColorExtrasTests()
}
runRendererExtrasTests()
runImageExtrasTests()
runCompositingTests()
MainActor.assumeIsolated { runRenderedLayerTests() }
MainActor.assumeIsolated { runResizableImageViewTests() }
runThumbnailCapTests()
MainActor.assumeIsolated { runPatternContextTests() }
runInteractionTests()
runGeometryValueTests()
runViewAdditionsTests()
runEventAdditionsTests()
runScrollViewAdditionsTests()
runLayoutGuideAdditionsTests()
runLayoutRegionTests()
runAppearanceProxyTests()
runAppearanceOrderTests()
runMenuElementTests()
runTraitEnvironmentTests()
runCollectionsAndTablesTests()
runTextInputAndEditingTests()
runTextOverlayTests()
runTextTransformerTests()
runPickerRowViewTests()
runSwitchTitleTests()
runSwitchMacIdiomTests()
runDateWheelTests()
runDateFieldTests()
runDateFieldEditingTests()
runColorTransformerTests()
MainActor.assumeIsolated {
    runTraitCollectionOverlayTests()
    runViewOverlayTests()
    runViewControllerOverlayTests()
    runImageAndControlOverlayTests()
}
// Before the system's UIKit is loaded, whose string drawing categories would take over.
runNaturalAlignmentDrawingTests()
runTextFieldDrawingTests()
runCollectionArchivingTests()
runPopUpMenuAccessoryTests()
runIndexPathFocusUpdateContextTests()
MainActor.assumeIsolated { runSceneOverlayTests(); runBarOverlayTests() }
MainActor.assumeIsolated { runSwiftOverlayGapTests() }
runRedeclaredMemberTests()
MainActor.assumeIsolated { runSymbolImageTests() }
MainActor.assumeIsolated { runImageViewSymbolEffectTests() }
runSendableValueTests()
runGraphicsConcurrencyTests()
MainActor.assumeIsolated { runDeclarationAttributeTests() }
runBodyIdentifiableTests()
runCollectionControllerNilTests()
MainActor.assumeIsolated { runCellAccessoryReflectionTests() }
runContainerArchivingTests()
runBarArchivingTests()
runTextArchivingTests()
MainActor.assumeIsolated { runProgramTraitTests() }
MainActor.assumeIsolated { runPropertyAttributeTests() }
MainActor.assumeIsolated { runGeometryFunctionNameTests() }
runAlignmentNumberingTests()
runIsolationAttributeTests()
MainActor.assumeIsolated { runCategoryPlacementTests() }
MainActor.assumeIsolated { runDiffableHandlersReflectionTests() }
runImageReaderReflectionTests()
MainActor.assumeIsolated { runArrangementStorageTests() }
runSearchArchivingTests()
MainActor.assumeIsolated { runUnsignedIntegerTests() }
MainActor.assumeIsolated { runListContentReflectionTests() }
MainActor.assumeIsolated { runTextFormattingAvailabilityTests() }
runBezierPathDescriptionTests()
MainActor.assumeIsolated { runTextFieldTruncationTests() }
MainActor.assumeIsolated { runBadgeCountTests() }
runSharedClassTests()
MainActor.assumeIsolated { runFontMetricsTests() }
runSqueezedPathTests()
MainActor.assumeIsolated { runNamedFontTests() }
MainActor.assumeIsolated { runFontFormTests() }
MainActor.assumeIsolated { runToolbarAdditionsTests() }
MainActor.assumeIsolated { runTextLayoutMetricsTests() }
runTableDrawingTests()
runCollectionListTests()
MainActor.assumeIsolated { runKeyDeliveryTests() }
MainActor.assumeIsolated { runEventDeliveryTests() }
MainActor.assumeIsolated { runFocusMovementTests() }
MainActor.assumeIsolated { runTextPointingTests() }
MainActor.assumeIsolated { runSearchBarEditingTests() }
MainActor.assumeIsolated { runTextAttachmentLayoutTests() }
MainActor.assumeIsolated { runHyphenationTests() }
MainActor.assumeIsolated { runTextItemTests() }
MainActor.assumeIsolated { runDetectedDataTests() }
MainActor.assumeIsolated { runFindBarTests() }
MainActor.assumeIsolated { runNavigationBarScrollingTests() }
MainActor.assumeIsolated { runSearchPresentationTests() }
MainActor.assumeIsolated { runContainerTransitionTests() }
MainActor.assumeIsolated { runMoreListTests() }
MainActor.assumeIsolated { runTabSidebarTests() }
MainActor.assumeIsolated { runSidebarBarTests() }
MainActor.assumeIsolated { runHiddenTabBarTests() }
MainActor.assumeIsolated { runInspectorColumnTests() }
MainActor.assumeIsolated { runInsetGroupedCornerTests() }
MainActor.assumeIsolated { runMenuPresentationTests() }
MainActor.assumeIsolated { runPerspectiveDrawingTests() }
MainActor.assumeIsolated { runPointerEffectTests() }
MainActor.assumeIsolated { runTouchDragTests() }
MainActor.assumeIsolated { runListDragTests() }
MainActor.assumeIsolated { runListDropTests() }
MainActor.assumeIsolated { runListPlaceholderTests() }
MainActor.assumeIsolated { runHeldAtEdgeTests() }
MainActor.assumeIsolated { runTextDragTests() }
MainActor.assumeIsolated { runTextDropTests() }
MainActor.assumeIsolated { runListFocusTests() }
MainActor.assumeIsolated { runMenuOpeningTests() }
MainActor.assumeIsolated { runOtherEventTests() }
MainActor.assumeIsolated { runLargeContentTests() }
MainActor.assumeIsolated { runNavigationMotionTests() }
MainActor.assumeIsolated { runColumnMotionTests() }
MainActor.assumeIsolated { runDropProgressTests() }
MainActor.assumeIsolated { runSearchSuggestionTests() }
MainActor.assumeIsolated { runContentUnavailablePresentationTests() }
MainActor.assumeIsolated { runViewMaskTests() }
MainActor.assumeIsolated { runContentSizeLimitTests() }
MainActor.assumeIsolated { runImageSizeAdjustingTests() }
MainActor.assumeIsolated { runBackgroundDrawingTests() }
MainActor.assumeIsolated { runBackgroundShadowTests() }
MainActor.assumeIsolated { runControlSpringLoadingTests() }
MainActor.assumeIsolated { runSegmentImageTests() }
MainActor.assumeIsolated { runAccessibilityIdentifierTests() }
MainActor.assumeIsolated { runKeptValueTests() }
MainActor.assumeIsolated { runAspectFitGuideTests() }
MainActor.assumeIsolated { runTouchSharingTests() }
MainActor.assumeIsolated { runTouchDefaultTests() }
MainActor.assumeIsolated { runBackgroundCustomViewTests() }
MainActor.assumeIsolated { runTabAccessoryTests() }
MainActor.assumeIsolated { runTabBarItemTests() }
MainActor.assumeIsolated { runTabBarMinimizingTests() }
MainActor.assumeIsolated { runHiddenByPushTests() }
MainActor.assumeIsolated { runBarItemDrawingTests() }
MainActor.assumeIsolated { runBarSpringLoadingTests() }
MainActor.assumeIsolated { runBarBehaviorTests() }
MainActor.assumeIsolated { runSheetTests() }
MainActor.assumeIsolated { runSheetAnimatorTests() }
MainActor.assumeIsolated { runPopoverTests() }
MainActor.assumeIsolated { runPopoverSourceTests() }
MainActor.assumeIsolated { runItemGroupTests() }
MainActor.assumeIsolated { runParentMoveTests() }
MainActor.assumeIsolated { runAdaptationTests() }
MainActor.assumeIsolated { runDismissalAnimatorTests() }
MainActor.assumeIsolated { runSheetSizingTests() }
MainActor.assumeIsolated { runPopoverBackgroundTests() }
MainActor.assumeIsolated { runSheetScrollingTests() }
MainActor.assumeIsolated { runSplitOverlayTests() }
MainActor.assumeIsolated { runRepresentativeItemTests() }
MainActor.assumeIsolated { runRenamingTests() }
MainActor.assumeIsolated { runSearchBarDecodedSizeTests() }
MainActor.assumeIsolated { runSidebarActionTests() }
MainActor.assumeIsolated { runTabArrangementTests() }
MainActor.assumeIsolated { runItemMenuTests() }
MainActor.assumeIsolated { runBarHidingTests() }
MainActor.assumeIsolated { runTextPasteTests() }
MainActor.assumeIsolated { runSelectionPartTests() }
MainActor.assumeIsolated {
    runTabStopTests()
    runTurnedTabTests()
    runManyTabsTests()
    runEndlessContainerTests()
    runTableRowSpanTests()
    runTurnedLineEndTests()
    runStandInLineTests()
    runScrollingTextUsedRectTests()
    runCellTruncationTests()
    runStyledLineTests()
    runLabelLineBreakTests()
    runVerticalTextTests()
    runModernVerticalTextTests()
    runRaisedLineTests()
    runLastLineTests()
    runRenderingSurfaceTests()
    runLimitedContainerTests()
    runGroupCustomizationTests()
    runEmptyKeyTests()
    runOverlongTabTests()
    runGlyphQuestionTests()
    runTextViewInputTests()
    runStyledLabelTests()
    runNestedAnimationTests()
    runAnimatedChangeTests()
    runPausedAnimatorTests()
    runAnimationEndTests()
    runAnimatorBlockTests()
    runTraitReadTests()
    runContextShadowTests()
    runOpaqueDrawingTests()
    runMenuWordingTests()
    runImageDrawingTests()
    runRoundedPathTests()
    runGivenColorTests()
    runStringBoundsTests()
    runAnchoredResizeTests()
    runFixedAttributeTests()
    runFixedStorageTests()
    runJoinedParagraphTests()
    runLinkedTextTests()
    runLeadingStyleTests()
}
runLineRoomTests()
runControlCharacterTests()
MainActor.assumeIsolated { runTextFieldLineTests() }
runBlockTruncationTests()
MainActor.assumeIsolated { runMadeViewTests() }
MainActor.assumeIsolated { runMadeConfigurationTests() }
MainActor.assumeIsolated { runMadeRaiseTests() }
MainActor.assumeIsolated { runRefusedInitTests() }
MainActor.assumeIsolated { runMadeInteractionTests() }
MainActor.assumeIsolated { runMadePointerTests() }
MainActor.assumeIsolated { runMadeDynamicsTests() }
MainActor.assumeIsolated { runMadeMenuTests() }
MainActor.assumeIsolated { runFormattingArchiveTests() }
runNewColorTests()
runNewValueTests()
MainActor.assumeIsolated { runNewSceneTests() }
runNewRendererTests()
MainActor.assumeIsolated { runValueArchivingTests() }
MainActor.assumeIsolated { runGestureArchivingTests() }
MainActor.assumeIsolated { runObjectDefaultTests() }
MainActor.assumeIsolated { runObjectDescriptionTests() }
MainActor.assumeIsolated { runBarDescriptionTests() }
MainActor.assumeIsolated {
    runTextObjectDescriptionTests()
    runSceneGeometryDescriptionTests()
    runBlankContentsTests()
    runResizedControlTests()
    runBlankDrawingTests()
    runViewStyleArchiveTests()
    runShapeInsetTests()
    runColorSubclassTests()
    runValueOddityTests()
    runConfiguredImageTests()
}
MainActor.assumeIsolated { runGestureDescriptionTests() }
MainActor.assumeIsolated { runContentScaleTests() }
MainActor.assumeIsolated { runGetterNameTests() }
runClassCreationTests()
MainActor.assumeIsolated { runTextInputOptionTests() }
MainActor.assumeIsolated { runTextUndoTests() }
MainActor.assumeIsolated { runControlDefaultTests() }
MainActor.assumeIsolated { runBaselineTests() }
MainActor.assumeIsolated { runControllerDefaultTests() }
MainActor.assumeIsolated { runNavigationDefaultTests() }
MainActor.assumeIsolated { runSplitDefaultTests() }
MainActor.assumeIsolated { runPageControllerDefaultTests() }
MainActor.assumeIsolated { runCollectionControllerDefaultTests() }
MainActor.assumeIsolated { runSearchDefaultTests() }
MainActor.assumeIsolated { runBarAppearanceDefaultTests() }
MainActor.assumeIsolated { runBarDefaultTests() }
MainActor.assumeIsolated { runTabDefaultTests() }
MainActor.assumeIsolated { runSystemControllerDefaultTests() }
MainActor.assumeIsolated { runTextAlternativeTests() }
MainActor.assumeIsolated { runCellImageAndSubtitleTests() }
MainActor.assumeIsolated { runCellHeightTests() }
MainActor.assumeIsolated { runInsetGroupedMarginTests() }
MainActor.assumeIsolated { runHeaderMarginTests() }
MainActor.assumeIsolated { runButtonKindPictureTests() }
MainActor.assumeIsolated { runButtonImageColorTests() }
MainActor.assumeIsolated { runSearchFieldHeightTests() }
MainActor.assumeIsolated { runBaselineSpacingTests() }
runLabelResizeTests()
runSettledLayoutTests()
MainActor.assumeIsolated { runGrayColorTests() }
MainActor.assumeIsolated { runMirroredConstraintTests() }
MainActor.assumeIsolated { runMirroredDistanceTests() }
MainActor.assumeIsolated { runScrolledConstraintTests() }
MainActor.assumeIsolated { runStackRuleTests() }
MainActor.assumeIsolated { runDarkStyleTests() }
MainActor.assumeIsolated { runLayerColorTests() }
MainActor.assumeIsolated { runTextSizeReloadTests() }
MainActor.assumeIsolated { runStackArchiveTests() }
MainActor.assumeIsolated { runListCellHeightTests() }
MainActor.assumeIsolated { runDiffableSelectionTests() }
MainActor.assumeIsolated { runPickerReloadTests() }
MainActor.assumeIsolated { runCalendarRangeTests() }
MainActor.assumeIsolated { runDatePickerDurationTests() }
MainActor.assumeIsolated { runMirroredMarginTests() }
MainActor.assumeIsolated { runMirroredCellTests() }
MainActor.assumeIsolated { runMirroredHeaderTests() }
MainActor.assumeIsolated { runHeaderContentTests() }
MainActor.assumeIsolated { runHeaderLabelTests() }
MainActor.assumeIsolated { runHeaderLabelMarginTests() }
MainActor.assumeIsolated { runEditedCellTests() }
MainActor.assumeIsolated { runMirroredCollectionTests() }
MainActor.assumeIsolated { runMirroredListTests() }
MainActor.assumeIsolated { runMirroredControlTests() }
MainActor.assumeIsolated { runMirroredFieldSizeTests() }
MainActor.assumeIsolated { runPressedButtonTests() }
MainActor.assumeIsolated { runButtonPlacementTests() }
MainActor.assumeIsolated { runInspectorRoomTests() }
MainActor.assumeIsolated { runControllerCallbackTests() }
MainActor.assumeIsolated { runDeferredChangeTests() }
MainActor.assumeIsolated { runOrientationAskingTests() }
MainActor.assumeIsolated { runSplitStartTests() }
MainActor.assumeIsolated { runInteractiveEndTests() }
MainActor.assumeIsolated { runHiddenTabTests() }
MainActor.assumeIsolated { runNavigationChangeTests() }
MainActor.assumeIsolated { runDeferredPresentationTests() }
MainActor.assumeIsolated { runInterruptedChangeTests() }
MainActor.assumeIsolated { runInterruptedPageTests() }
MainActor.assumeIsolated { runPresentationReleaseTests() }
MainActor.assumeIsolated { runContainerProgramTests() }
MainActor.assumeIsolated { runControllerMarginTests() }
MainActor.assumeIsolated { runTransitionCoordinatorTests() }
MainActor.assumeIsolated { runLargeTitleShiftTests() }
MainActor.assumeIsolated { runSplitCollapseTests() }
MainActor.assumeIsolated { runCompactSearchTests() }
MainActor.assumeIsolated { runMoreListOrderTests() }
MainActor.assumeIsolated { runReadableGuideTests() }
MainActor.assumeIsolated { runTableReadableWidthTests() }
MainActor.assumeIsolated { runTableSafeAreaTests() }
MainActor.assumeIsolated { runHeaderSafeAreaTests() }
MainActor.assumeIsolated { runTableScrollPlaceTests() }
MainActor.assumeIsolated { runTableUpdatePlaceTests() }
MainActor.assumeIsolated { runTableEndTests() }
MainActor.assumeIsolated { runFillerRowTests() }
MainActor.assumeIsolated { runControllerTableTests() }
MainActor.assumeIsolated { runListSelectionTests() }
MainActor.assumeIsolated { runInsertedTextTests() }
MainActor.assumeIsolated { runIndentedCellTests() }
MainActor.assumeIsolated { runHeaderPaddingTests() }
MainActor.assumeIsolated { runCellReadBackTests() }
MainActor.assumeIsolated { runGuideTests() }
MainActor.assumeIsolated { runListMarginTests() }
MainActor.assumeIsolated { runCollectionScrollPlaceTests() }
MainActor.assumeIsolated { runCollectionUpdatePlaceTests() }
MainActor.assumeIsolated { runContentInsetsReferenceTests() }
MainActor.assumeIsolated { runSectionScrollingTests() }
MainActor.assumeIsolated { runSectionDragTests() }
MainActor.assumeIsolated { runSectionLayoutChangeTests() }
MainActor.assumeIsolated { runLayoutStopTests() }
MainActor.assumeIsolated { runAutoresizedPixelTests() }
MainActor.assumeIsolated { runTurnedResizeTests() }
MainActor.assumeIsolated { runStackRoomTests() }
MainActor.assumeIsolated { runScrollableAxisTests() }
MainActor.assumeIsolated { runWrappedTextLayoutTests() }
MainActor.assumeIsolated { runImageGlyphTests() }
MainActor.assumeIsolated { runStepperRepeatTests() }
MainActor.assumeIsolated { runPageControlDragTests() }
MainActor.assumeIsolated { runInputSuggestionTests() }
MainActor.assumeIsolated { runSectionScrollToTests() }
MainActor.assumeIsolated { runBarResizeTests() }
MainActor.assumeIsolated { runSlideInBlockTests() }
// Every test above runs over one UIKit. The one below runs last, because it loads the system's Link
// Presentation, which needs a UIKit of its own: add tests above this line.
runLoadedImageTests("after the tests")
if loaderSubstitutesBuiltFrameworks {
    // The loader would give this UIKit to what the system's Link Presentation loads. On Mac Catalyst 27.0
    // the program is then stopped inside dlopen: a system library looks up _UIApplicationIsExtension in
    // UIKit, finds none in this one, and raises an exception nothing can catch.
    print("not run: document properties' link metadata, since DYLD_FRAMEWORK_PATH gives the system's Link Presentation this UIKit")
} else {
    runDocumentMetadataTests()
    runLoadedImageTestsAfterLinkPresentation()
}
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
