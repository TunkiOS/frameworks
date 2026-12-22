#pragma once
#include <os/availability.h>
#include <OpenAL/al.h>
#include <OpenAL/alc.h>

#define ALC_MAC_OSX_CONVERT_DATA_UPON_LOADING 0xF001

typedef ALvoid (*alcMacOSXRenderingQualityProcPtr)(ALint);
typedef ALvoid (*alMacOSXRenderChannelCountProcPtr)(ALint);
typedef ALvoid (*alcMacOSXMixerMaxiumumBussesProcPtr)(ALint);
typedef ALvoid (*alcMacOSXMixerOutputRateProcPtr)(ALdouble);
typedef ALint (*alcMacOSXGetRenderingQualityProcPtr)(void);
typedef ALint (*alMacOSXGetRenderChannelCountProcPtr)(void);
typedef ALint (*alcMacOSXGetMixerMaxiumumBussesProcPtr)(void);
typedef ALdouble (*alcMacOSXGetMixerOutputRateProcPtr)(void);

#define ALC_MAC_OSX_SPATIAL_RENDERING_QUALITY_HIGH 'rqhi'
#define ALC_MAC_OSX_SPATIAL_RENDERING_QUALITY_LOW 'rdlo'
#define ALC_MAC_OSX_RENDER_CHANNEL_COUNT_STEREO 'rcst'
#define ALC_MAC_OSX_RENDER_CHANNEL_COUNT_MULTICHANNEL 'rcmc'

typedef ALvoid (*alSourceRenderingQualityProcPtr)(ALuint, ALint);
typedef ALint (*alSourceGetRenderingQualityProcPtr)(ALuint);
typedef ALvoid (*alBufferDataStaticProcPtr)(ALint, ALenum, const ALvoid * _Nonnull, ALsizei, ALsizei);

#define AL_QUEUE_HAS_LOOPED 0x9000

typedef ALvoid (*alSourceNotificationProc)(ALuint, ALuint, ALvoid * _Nullable);
typedef ALenum (*alSourceAddNotificationProcPtr)(ALuint, ALuint, alSourceNotificationProc _Nonnull, ALvoid * _Nullable);
typedef ALvoid (*alSourceRemoveNotificationProcPtr)(ALuint, ALuint, alSourceNotificationProc _Nonnull, ALvoid * _Nullable);
typedef ALenum (*alcASAGetSourceProcPtr)(ALuint, ALuint, ALvoid * _Nonnull, ALuint * _Nonnull);
typedef ALenum (*alcASASetSourceProcPtr)(ALuint, ALuint, ALvoid * _Nonnull, ALuint);
typedef ALenum (*alcASAGetListenerProcPtr)(ALuint, ALvoid * _Nonnull, ALuint * _Nonnull);
typedef ALenum (*alcASASetListenerProcPtr)(ALuint, ALvoid * _Nonnull, ALuint);

#define ALC_ASA_REVERB_ON 'rvon'
#define ALC_ASA_REVERB_GLOBAL_LEVEL 'rvgl'
#define ALC_ASA_REVERB_ROOM_TYPE 'rvrt'
#define ALC_ASA_REVERB_ROOM_TYPE_SmallRoom 0
#define ALC_ASA_REVERB_ROOM_TYPE_MediumRoom 1
#define ALC_ASA_REVERB_ROOM_TYPE_LargeRoom 2
#define ALC_ASA_REVERB_ROOM_TYPE_MediumHall 3
#define ALC_ASA_REVERB_ROOM_TYPE_LargeHall 4
#define ALC_ASA_REVERB_ROOM_TYPE_Plate 5
#define ALC_ASA_REVERB_ROOM_TYPE_MediumChamber 6
#define ALC_ASA_REVERB_ROOM_TYPE_LargeChamber 7
#define ALC_ASA_REVERB_ROOM_TYPE_Cathedral 8
#define ALC_ASA_REVERB_ROOM_TYPE_LargeRoom2 9
#define ALC_ASA_REVERB_ROOM_TYPE_MediumHall2 10
#define ALC_ASA_REVERB_ROOM_TYPE_MediumHall3 11
#define ALC_ASA_REVERB_ROOM_TYPE_LargeHall2 12
#define ALC_ASA_REVERB_PRESET 'rvps'
#define ALC_ASA_REVERB_EQ_GAIN 'rveg'
#define ALC_ASA_REVERB_EQ_BANDWITH 'rveb'
#define ALC_ASA_REVERB_EQ_FREQ 'rvef'
#define ALC_ASA_REVERB_QUALITY 'rvqt'
#define ALC_ASA_REVERB_QUALITY_Max 0x7F
#define ALC_ASA_REVERB_QUALITY_High 0x60
#define ALC_ASA_REVERB_QUALITY_Medium 0x40
#define ALC_ASA_REVERB_QUALITY_Low 0x20
#define ALC_ASA_REVERB_QUALITY_Min 0
#define ALC_ASA_REVERB_SEND_LEVEL 'rvsl'
#define ALC_ASA_OCCLUSION 'occl'
#define ALC_ASA_OBSTRUCTION 'obst'
#define ALC_ASA_ROGER_BEEP_ENABLE 'rben'
#define ALC_ASA_ROGER_BEEP_ON 'rbon'
#define ALC_ASA_ROGER_BEEP_GAIN 'rbgn'
#define ALC_ASA_ROGER_BEEP_SENSITIVITY 'rbsn'
#define ALC_ASA_ROGER_BEEP_TYPE 'rbtp'
#define ALC_ASA_ROGER_BEEP_PRESET 'rbps'
#define ALC_ASA_ROGER_BEEP_TYPE_quindartone 0
#define ALC_ASA_ROGER_BEEP_TYPE_whitenoise 1
#define ALC_ASA_ROGER_BEEP_TYPE_walkietalkie 2
#define ALC_ASA_ROGER_BEEP_SENSITIVITY_Light 0
#define ALC_ASA_ROGER_BEEP_SENSITIVITY_Medium 1
#define ALC_ASA_ROGER_BEEP_SENSITIVITY_Heavy 2
#define ALC_ASA_DISTORTION_ENABLE 'dsen'
#define ALC_ASA_DISTORTION_ON 'dson'
#define ALC_ASA_DISTORTION_MIX 'dsmx'
#define ALC_ASA_DISTORTION_TYPE 'dstp'
#define ALC_ASA_DISTORTION_PRESET 'dsps'
#define ALC_ASA_DISTORTION_TYPE_BitBrush 0
#define ALC_ASA_DISTORTION_TYPE_BufferBeats 1
#define ALC_ASA_DISTORTION_TYPE_LoFi 2
#define ALC_ASA_DISTORTION_TYPE_BrokenSpeaker 3
#define ALC_ASA_DISTORTION_TYPE_Cellphone 4
#define ALC_ASA_DISTORTION_TYPE_Decimated1 5
#define ALC_ASA_DISTORTION_TYPE_Decimated2 6
#define ALC_ASA_DISTORTION_TYPE_Decimated3 7
#define ALC_ASA_DISTORTION_TYPE_Decimated4 8
#define ALC_ASA_DISTORTION_TYPE_DistortedFunk 9
#define ALC_ASA_DISTORTION_TYPE_DistortionCubed 10
#define ALC_ASA_DISTORTION_TYPE_DistortionSquared 11
#define ALC_ASA_DISTORTION_TYPE_Echo1 12
#define ALC_ASA_DISTORTION_TYPE_Echo2 13
#define ALC_ASA_DISTORTION_TYPE_EchoTight1 14
#define ALC_ASA_DISTORTION_TYPE_EchoTight2 15
#define ALC_ASA_DISTORTION_TYPE_EverythingBroken 16
#define ALC_ASA_DISTORTION_TYPE_AlienChatter 17
#define ALC_ASA_DISTORTION_TYPE_CosmicInteference 18
#define ALC_ASA_DISTORTION_TYPE_GoldenPi 19
#define ALC_ASA_DISTORTION_TYPE_RadioTower 20
#define ALC_ASA_DISTORTION_TYPE_Waves 21

typedef ALvoid (*alcOutputCapturerPrepareProcPtr)(ALCuint, ALCenum, ALCsizei);
typedef ALvoid (*alcOutputCapturerStartProcPtr)(void);
typedef ALvoid (*alcOutputCapturerStopProcPtr)(void);
typedef ALint (*alcOutputCapturerAvailableSamplesProcPtr)(void);
typedef ALvoid (*alcOutputCapturerSamplesProcPtr)(ALCvoid * _Nonnull, ALCsizei);
