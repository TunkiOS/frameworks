import Foundation

// The accessibility settings and assistive technologies a program can ask
// about. This UIKit has no settings of its own for them and runs no
// assistive technology, so each answers as the system's settings are when
// nobody has changed them: off, but for video autoplay and shake to undo,
// which are on.
//
// Each header declaration has a Swift name of UIAccessibility's, so the
// functions are exported by their C names from Swift functions of other
// names.

/// VoiceOver is not running.
@c(UIAccessibilityIsVoiceOverRunning) public func _compatAccessibilityIsVoiceOverRunning() -> Bool { false }
/// Audio is not mixed to mono.
@c(UIAccessibilityIsMonoAudioEnabled) public func _compatAccessibilityIsMonoAudioEnabled() -> Bool { false }
/// Closed captions are not asked for.
@c(UIAccessibilityIsClosedCaptioningEnabled) public func _compatAccessibilityIsClosedCaptioningEnabled() -> Bool { false }
/// Colors are not inverted.
@c(UIAccessibilityIsInvertColorsEnabled) public func _compatAccessibilityIsInvertColorsEnabled() -> Bool { false }
/// No Guided Access session runs.
@c(UIAccessibilityIsGuidedAccessEnabled) public func _compatAccessibilityIsGuidedAccessEnabled() -> Bool { false }
/// Bold text is not asked for.
@c(UIAccessibilityIsBoldTextEnabled) public func _compatAccessibilityIsBoldTextEnabled() -> Bool { false }
/// Buttons have no shapes drawn round them.
@c(UIAccessibilityButtonShapesEnabled) public func _compatAccessibilityButtonShapesEnabled() -> Bool { false }
/// The screen is in color.
@c(UIAccessibilityIsGrayscaleEnabled) public func _compatAccessibilityIsGrayscaleEnabled() -> Bool { false }
/// Transparency is not reduced.
@c(UIAccessibilityIsReduceTransparencyEnabled) public func _compatAccessibilityIsReduceTransparencyEnabled() -> Bool { false }
/// Motion is not reduced.
@c(UIAccessibilityIsReduceMotionEnabled) public func _compatAccessibilityIsReduceMotionEnabled() -> Bool { false }
/// Transitions may slide.
@c(UIAccessibilityPrefersCrossFadeTransitions) public func _compatAccessibilityPrefersCrossFadeTransitions() -> Bool { false }
/// Videos may play by themselves, as they may by default.
@c(UIAccessibilityIsVideoAutoplayEnabled) public func _compatAccessibilityIsVideoAutoplayEnabled() -> Bool { true }
/// System colors are not darkened.
@c(UIAccessibilityDarkerSystemColorsEnabled) public func _compatAccessibilityDarkerSystemColorsEnabled() -> Bool { false }
/// Switch Control is not running.
@c(UIAccessibilityIsSwitchControlRunning) public func _compatAccessibilityIsSwitchControlRunning() -> Bool { false }
/// Selections cannot be spoken.
@c(UIAccessibilityIsSpeakSelectionEnabled) public func _compatAccessibilityIsSpeakSelectionEnabled() -> Bool { false }
/// The screen cannot be spoken.
@c(UIAccessibilityIsSpeakScreenEnabled) public func _compatAccessibilityIsSpeakScreenEnabled() -> Bool { false }
/// Shaking undoes, as it does by default.
@c(UIAccessibilityIsShakeToUndoEnabled) public func _compatAccessibilityIsShakeToUndoEnabled() -> Bool { true }
/// AssistiveTouch is not running.
@c(UIAccessibilityIsAssistiveTouchRunning) public func _compatAccessibilityIsAssistiveTouchRunning() -> Bool { false }
/// Color alone may carry meaning.
@c(UIAccessibilityShouldDifferentiateWithoutColor) public func _compatAccessibilityShouldDifferentiateWithoutColor() -> Bool { false }
/// Switches show no on and off labels.
@c(UIAccessibilityIsOnOffSwitchLabelsEnabled) public func _compatAccessibilityIsOnOffSwitchLabelsEnabled() -> Bool { false }
/// No hearing device is paired.
@c(UIAccessibilityHearingDevicePairedEar) public func _compatAccessibilityHearingDevicePairedEar() -> UIAccessibility.HearingDeviceEar { [] }
