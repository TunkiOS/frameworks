// The constants CoreHaptics exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreHaptics/CoreHaptics.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

CHHapticAudioResourceKey CHHapticAudioResourceKeyLoopEnabled = @"LoopEnabled";
CHHapticAudioResourceKey CHHapticAudioResourceKeyUseVolumeEnvelope = @"UseVolumeEnvelope";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioAttackTimeControl = @"AudioAttackTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioBrightnessControl = @"AudioBrightnessControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioDecayTimeControl = @"AudioDecayTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioPanControl = @"AudioPanControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioPitchControl = @"AudioPitchControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioReleaseTimeControl = @"AudioReleaseTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioVolumeControl = @"AudioVolumeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticAttackTimeControl = @"HapticAttackTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticDecayTimeControl = @"HapticDecayTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticIntensityControl = @"HapticIntensityControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticReleaseTimeControl = @"HapticReleaseTimeControl";
CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticSharpnessControl = @"HapticSharpnessControl";
CHHapticEventParameterID CHHapticEventParameterIDAttackTime = @"AttackTime";
CHHapticEventParameterID CHHapticEventParameterIDAudioBrightness = @"AudioBrightness";
CHHapticEventParameterID CHHapticEventParameterIDAudioPan = @"AudioPan";
CHHapticEventParameterID CHHapticEventParameterIDAudioPitch = @"AudioPitch";
CHHapticEventParameterID CHHapticEventParameterIDAudioVolume = @"AudioVolume";
CHHapticEventParameterID CHHapticEventParameterIDDecayTime = @"DecayTime";
CHHapticEventParameterID CHHapticEventParameterIDHapticIntensity = @"HapticIntensity";
CHHapticEventParameterID CHHapticEventParameterIDHapticSharpness = @"HapticSharpness";
CHHapticEventParameterID CHHapticEventParameterIDReleaseTime = @"ReleaseTime";
CHHapticEventParameterID CHHapticEventParameterIDSustained = @"Sustained";
CHHapticEventType CHHapticEventTypeAudioContinuous = @"AudioContinuous";
CHHapticEventType CHHapticEventTypeAudioCustom = @"AudioCustom";
CHHapticEventType CHHapticEventTypeHapticContinuous = @"HapticContinuous";
CHHapticEventType CHHapticEventTypeHapticTransient = @"HapticTransient";
CHHapticPatternKey CHHapticPatternKeyEvent = @"Event";
CHHapticPatternKey CHHapticPatternKeyEventDuration = @"EventDuration";
CHHapticPatternKey CHHapticPatternKeyEventParameters = @"EventParameters";
CHHapticPatternKey CHHapticPatternKeyEventType = @"EventType";
CHHapticPatternKey CHHapticPatternKeyEventWaveformLoopEnabled = @"EventWaveformLoopEnabled";
CHHapticPatternKey CHHapticPatternKeyEventWaveformPath = @"EventWaveformPath";
CHHapticPatternKey CHHapticPatternKeyEventWaveformUseVolumeEnvelope = @"EventWaveformUseVolumeEnvelope";
CHHapticPatternKey CHHapticPatternKeyParameter = @"Parameter";
CHHapticPatternKey CHHapticPatternKeyParameterCurve = @"ParameterCurve";
CHHapticPatternKey CHHapticPatternKeyParameterCurveControlPoints = @"ParameterCurveControlPoints";
CHHapticPatternKey CHHapticPatternKeyParameterID = @"ParameterID";
CHHapticPatternKey CHHapticPatternKeyParameterValue = @"ParameterValue";
CHHapticPatternKey CHHapticPatternKeyPattern = @"Pattern";
CHHapticPatternKey CHHapticPatternKeyTime = @"Time";
CHHapticPatternKey CHHapticPatternKeyVersion = @"Version";
