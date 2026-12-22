// The constants CoreMediaIO exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreMediaIO/CoreMediaIO.h>
#import <CoreMediaIO/CMIOExtension.h>
#import <CoreMediaIO/CMIOExtensionDevice.h>
#import <CoreMediaIO/CMIOExtensionProperties.h>
#import <CoreMediaIO/CMIOExtensionProvider.h>
#import <CoreMediaIO/CMIOExtensionStream.h>
#import <CoreMediaIO/CMIOHardware.h>
#import <CoreMediaIO/CMIOHardwareControl.h>
#import <CoreMediaIO/CMIOHardwareDevice.h>
#import <CoreMediaIO/CMIOHardwareObject.h>
#import <CoreMediaIO/CMIOHardwarePlugIn.h>
#import <CoreMediaIO/CMIOHardwareStream.h>
#import <CoreMediaIO/CMIOHardwareSystem.h>
#import <CoreMediaIO/CMIOSampleBuffer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Nonnull CMIOExtensionInfoDictionaryKey = @"CMIOExtension";
NSString *const _Nonnull CMIOExtensionMachServiceNameKey = @"CMIOExtensionMachServiceName";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceCanBeDefaultInputDevice = @"CMIOExtensionPropertyDeviceCanBeDefaultInputDevice";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceCanBeDefaultOutputDevice = @"CMIOExtensionPropertyDeviceCanBeDefaultOutputDevice";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceIsSuspended = @"CMIOExtensionPropertyDeviceIsSuspended";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceLatency = @"CMIOExtensionPropertyDeviceLatency";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceLinkedCoreAudioDeviceUID = @"CMIOExtensionPropertyDeviceLinkedCoreAudioDeviceUID";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceModel = @"CMIOExtensionPropertyDeviceModel";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceTransportType = @"CMIOExtensionPropertyDeviceTransportType";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyProviderManufacturer = @"CMIOExtensionPropertyProviderManufacturer";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyProviderName = @"CMIOExtensionPropertyProviderName";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamActiveFormatIndex = @"CMIOExtensionPropertyStreamActiveFormatIndex";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamFrameDuration = @"CMIOExtensionPropertyStreamFrameDuration";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamLatency = @"CMIOExtensionPropertyStreamLatency";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamMaxFrameDuration = @"CMIOExtensionPropertyStreamMaxFrameDuration";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBufferQueueSize = @"CMIOExtensionPropertyStreamSinkBufferQueueSize";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBufferUnderrunCount = @"CMIOExtensionPropertyStreamSinkBufferUnderrunCount";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBuffersRequiredForStartup = @"CMIOExtensionPropertyStreamSinkBuffersRequiredForStartup";
const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkEndOfData = @"CMIOExtensionPropertyStreamSinkEndOfData";
CFStringRef kCMIOBlockBufferAttachmentKey_CVPixelBufferReference = CFSTR("com.apple.cmio.block_buffer_attachment.cv_pixel_buffer_reference");
CFStringRef kCMIOSampleBufferAttachmentKey_CAAudioTimeStamp = CFSTR("com.apple.cmio.buffer_attachment.audio.core_audio_audio_time_stamp");
CFStringRef kCMIOSampleBufferAttachmentKey_ClientSequenceID = CFSTR("com.apple.cmio.buffer_attachment.client_sequence_id");
CFStringRef kCMIOSampleBufferAttachmentKey_ClosedCaptionSampleBuffer = CFSTR("com.apple.cmio.buffer_attachment.closed_caption_sample_buffer");
CFStringRef kCMIOSampleBufferAttachmentKey_DiscontinuityFlags = CFSTR("com.apple.cmio.buffer_attachment.discontinuity_flags");
CFStringRef kCMIOSampleBufferAttachmentKey_HDV1_PackData = CFSTR("com.apple.cmio.buffer_attachment.hdv1.pack_data");
CFStringRef kCMIOSampleBufferAttachmentKey_HDV2_VAUX = CFSTR("com.apple.cmio.buffer_attachment.hdv2.vaux");
CFStringRef kCMIOSampleBufferAttachmentKey_HostTime = CFSTR("com.apple.cmio.buffer_attachment.hosttime");
CFStringRef kCMIOSampleBufferAttachmentKey_MouseAndKeyboardModifiers = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers");
CFStringRef kCMIOSampleBufferAttachmentKey_MuxedSourcePresentationTimeStamp = CFSTR("com.apple.cmio.buffer_attachment.muxed.source_presentation_timestamp");
CFStringRef kCMIOSampleBufferAttachmentKey_NativeSMPTEFrameCount = CFSTR("com.apple.cmio.buffer_attachment.native_smpte_framecount");
CFStringRef kCMIOSampleBufferAttachmentKey_NoDataMarker = CFSTR("com.apple.cmio.buffer_attachment.marker.no_data");
CFStringRef kCMIOSampleBufferAttachmentKey_NumberOfVideoFramesInBuffer = CFSTR("com.apple.cmio.buffer_attachment.video.number_of_frames_in_buffer");
CFStringRef kCMIOSampleBufferAttachmentKey_NumberOfVideoFramesInGOP = CFSTR("com.apple.cmio.buffer_attachment.video.number_of_frames_in_gop");
CFStringRef kCMIOSampleBufferAttachmentKey_PixelBufferOverlaidByStaticImage = CFSTR("com.apple.cmio.buffer_attachment.overlaid_by_static_image");
CFStringRef kCMIOSampleBufferAttachmentKey_PulldownCadenceInfo = CFSTR("com.apple.cmio.buffer_attachment.pulldown_cadence_info");
CFStringRef kCMIOSampleBufferAttachmentKey_RepeatedBufferContents = CFSTR("com.apple.cmio.buffer_attachment.repeated_buffer_contents");
CFStringRef kCMIOSampleBufferAttachmentKey_SMPTETime = CFSTR("com.apple.cmio.buffer_attachment.core_audio_smpte_time");
CFStringRef kCMIOSampleBufferAttachmentKey_SequenceNumber = CFSTR("com.apple.cmio.buffer_attachment.sequence_number");
CFStringRef kCMIOSampleBufferAttachmentKey_SourceAudioFormatDescription = CFSTR("com.apple.cmio.buffer_attachment.source_audio_format_description");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorFrameRect = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_frame_rect");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorIsDrawnInFramebuffer = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_is_drawn_in_frame_buffer");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorIsVisible = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_visible");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorPositionX = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_position_x");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorPositionY = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_position_y");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorReference = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_reference");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorScale = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_scale");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorSeed = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.cursor_seed");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_KeyboardModifiers = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.key_modifiers");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_KeyboardModifiersEvent = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.key_modifiers_event");
CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_MouseButtonState = CFSTR("com.apple.cmio.buffer_attachment.mouse_and_keyboard_modifiers.mouse_button_state");
