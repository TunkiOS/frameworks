#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The numbers of companies.
enum BluetoothCompanyIdentifers {
    /// The company number of EricssonTechnologyLicensing.
    kBluetoothCompanyIdentiferEricssonTechnologyLicensing = 0,
    /// The company number of NokiaMobilePhones.
    kBluetoothCompanyIdentiferNokiaMobilePhones = 1,
    /// The company number of Intel.
    kBluetoothCompanyIdentiferIntel = 2,
    /// The company number of IBM.
    kBluetoothCompanyIdentiferIBM = 3,
    /// The company number of Toshiba.
    kBluetoothCompanyIdentiferToshiba = 4,
    /// The company number of 3Com.
    kBluetoothCompanyIdentifer3Com = 5,
    /// The company number of Microsoft.
    kBluetoothCompanyIdentiferMicrosoft = 6,
    /// The company number of Lucent.
    kBluetoothCompanyIdentiferLucent = 7,
    /// The company number of Motorola.
    kBluetoothCompanyIdentiferMotorola = 8,
    /// The company number of InfineonTechnologiesAG.
    kBluetoothCompanyIdentiferInfineonTechnologiesAG = 9,
    /// The company number of CambridgeSiliconRadio.
    kBluetoothCompanyIdentiferCambridgeSiliconRadio = 10,
    /// The company number of SiliconWave.
    kBluetoothCompanyIdentiferSiliconWave = 11,
    /// The company number of DigianswerAS.
    kBluetoothCompanyIdentiferDigianswerAS = 12,
    /// The company number of TexasInstruments.
    kBluetoothCompanyIdentiferTexasInstruments = 13,
    /// The company number of ParthusTechnologies.
    kBluetoothCompanyIdentiferParthusTechnologies = 14,
    /// The company number of Broadcom.
    kBluetoothCompanyIdentiferBroadcom = 15,
    /// The company number of MitelSemiconductor.
    kBluetoothCompanyIdentiferMitelSemiconductor = 16,
    /// The company number of Widcomm.
    kBluetoothCompanyIdentiferWidcomm = 17,
    /// The company number of Zeevo.
    kBluetoothCompanyIdentiferZeevo = 18,
    /// The company number of Atmel.
    kBluetoothCompanyIdentiferAtmel = 19,
    /// The company number of MistubishiElectric.
    kBluetoothCompanyIdentiferMistubishiElectric = 20,
    /// The company number of RTXTelecom.
    kBluetoothCompanyIdentiferRTXTelecom = 21,
    /// The company number of KCTechnology.
    kBluetoothCompanyIdentiferKCTechnology = 22,
    /// The company number of Newlogic.
    kBluetoothCompanyIdentiferNewlogic = 23,
    /// The company number of Transilica.
    kBluetoothCompanyIdentiferTransilica = 24,
    /// The company number of RohdeandSchwarz.
    kBluetoothCompanyIdentiferRohdeandSchwarz = 25,
    /// The company number of TTPCom.
    kBluetoothCompanyIdentiferTTPCom = 26,
    /// The company number of SigniaTechnologies.
    kBluetoothCompanyIdentiferSigniaTechnologies = 27,
    /// The company number of ConexantSystems.
    kBluetoothCompanyIdentiferConexantSystems = 28,
    /// The company number of Qualcomm.
    kBluetoothCompanyIdentiferQualcomm = 29,
    /// The company number of Inventel.
    kBluetoothCompanyIdentiferInventel = 30,
    /// The company number of AVMBerlin.
    kBluetoothCompanyIdentiferAVMBerlin = 31,
    /// The company number of Bandspeed.
    kBluetoothCompanyIdentiferBandspeed = 32,
    /// The company number of Mansella.
    kBluetoothCompanyIdentiferMansella = 33,
    /// The company number of NEC.
    kBluetoothCompanyIdentiferNEC = 34,
    /// The company number of WavePlusTechnology.
    kBluetoothCompanyIdentiferWavePlusTechnology = 35,
    /// The company number of Alcatel.
    kBluetoothCompanyIdentiferAlcatel = 36,
    /// The company number of PhilipsSemiconductor.
    kBluetoothCompanyIdentiferPhilipsSemiconductor = 37,
    /// The company number of CTechnologies.
    kBluetoothCompanyIdentiferCTechnologies = 38,
    /// The company number of OpenInterface.
    kBluetoothCompanyIdentiferOpenInterface = 39,
    /// The company number of RFCMicroDevices.
    kBluetoothCompanyIdentiferRFCMicroDevices = 40,
    /// The company number of Hitachi.
    kBluetoothCompanyIdentiferHitachi = 41,
    /// The company number of SymbolTechnologies.
    kBluetoothCompanyIdentiferSymbolTechnologies = 42,
    /// The company number of Tenovis.
    kBluetoothCompanyIdentiferTenovis = 43,
    /// The company number of MacronixInternational.
    kBluetoothCompanyIdentiferMacronixInternational = 44,
    /// The company number of GCTSemiconductor.
    kBluetoothCompanyIdentiferGCTSemiconductor = 45,
    /// The company number of NorwoodSystems.
    kBluetoothCompanyIdentiferNorwoodSystems = 46,
    /// The company number of MewTelTechnology.
    kBluetoothCompanyIdentiferMewTelTechnology = 47,
    /// The company number of STMicroelectronics.
    kBluetoothCompanyIdentiferSTMicroelectronics = 48,
    /// The company number of Synopsys.
    kBluetoothCompanyIdentiferSynopsys = 49,
    /// The company number of RedMCommunications.
    kBluetoothCompanyIdentiferRedMCommunications = 50,
    /// The company number of Commil.
    kBluetoothCompanyIdentiferCommil = 51,
    /// The company number of CATC.
    kBluetoothCompanyIdentiferCATC = 52,
    /// The company number of Eclipse.
    kBluetoothCompanyIdentiferEclipse = 53,
    /// The company number of RenesasTechnology.
    kBluetoothCompanyIdentiferRenesasTechnology = 54,
    /// The company number of Mobilian.
    kBluetoothCompanyIdentiferMobilian = 55,
    /// The company number of Terax.
    kBluetoothCompanyIdentiferTerax = 56,
    /// The company number of IntegratedSystemSolution.
    kBluetoothCompanyIdentiferIntegratedSystemSolution = 57,
    /// The company number of MatsushitaElectricIndustrial.
    kBluetoothCompanyIdentiferMatsushitaElectricIndustrial = 58,
    /// The company number of Gennum.
    kBluetoothCompanyIdentiferGennum = 59,
    /// The company number of ResearchInMotion.
    kBluetoothCompanyIdentiferResearchInMotion = 60,
    /// The company number of IPextreme.
    kBluetoothCompanyIdentiferIPextreme = 61,
    /// The company number of SystemsAndChips.
    kBluetoothCompanyIdentiferSystemsAndChips = 62,
    /// The company number of BluetoothSIG.
    kBluetoothCompanyIdentiferBluetoothSIG = 63,
    /// The company number of SeikoEpson.
    kBluetoothCompanyIdentiferSeikoEpson = 64,
    /// The company number of IntegratedSiliconSolution.
    kBluetoothCompanyIdentiferIntegratedSiliconSolution = 65,
    /// The company number of CONWISETechnology.
    kBluetoothCompanyIdentiferCONWISETechnology = 66,
    /// The company number of ParrotSA.
    kBluetoothCompanyIdentiferParrotSA = 67,
    /// The company number of SocketCommunications.
    kBluetoothCompanyIdentiferSocketCommunications = 68,
    /// The company number of AtherosCommunications.
    kBluetoothCompanyIdentiferAtherosCommunications = 69,
    /// The company number of MediaTek.
    kBluetoothCompanyIdentiferMediaTek = 70,
    /// The company number of Bluegiga.
    kBluetoothCompanyIdentiferBluegiga = 71,
    /// The company number of MarvellTechnologyGroup.
    kBluetoothCompanyIdentiferMarvellTechnologyGroup = 72,
    /// The company number of 3DSP.
    kBluetoothCompanyIdentifer3DSP = 73,
    /// The company number of AccelSemiconductor.
    kBluetoothCompanyIdentiferAccelSemiconductor = 74,
    /// The company number of ContinentialAutomotiveSystems.
    kBluetoothCompanyIdentiferContinentialAutomotiveSystems = 75,
    /// The company number of Apple.
    kBluetoothCompanyIdentiferApple = 76,
    /// The company number of StaccatoCommunications.
    kBluetoothCompanyIdentiferStaccatoCommunications = 77,
    /// The company number of AvagoTechnologies.
    kBluetoothCompanyIdentiferAvagoTechnologies = 78,
    /// The company number of APT.
    kBluetoothCompanyIdentiferAPT = 79,
    /// The company number of SiRFTechnology.
    kBluetoothCompanyIdentiferSiRFTechnology = 80,
    /// The company number of TZeroTechnologies.
    kBluetoothCompanyIdentiferTZeroTechnologies = 81,
    /// The company number of JandM.
    kBluetoothCompanyIdentiferJandM = 82,
    /// The company number of Free2Move.
    kBluetoothCompanyIdentiferFree2Move = 83,
    /// The company number of 3DiJoy.
    kBluetoothCompanyIdentifer3DiJoy = 84,
    /// The company number of Plantronics.
    kBluetoothCompanyIdentiferPlantronics = 85,
    /// The company number of SonyEricssonMobileCommunications.
    kBluetoothCompanyIdentiferSonyEricssonMobileCommunications = 86,
    /// The company number of HarmonInternational.
    kBluetoothCompanyIdentiferHarmonInternational = 87,
    /// The company number of Visio.
    kBluetoothCompanyIdentiferVisio = 88,
    /// The company number of NordicSemiconductor.
    kBluetoothCompanyIdentiferNordicSemiconductor = 89,
    /// The company number of EMMicroElectronicMarin.
    kBluetoothCompanyIdentiferEMMicroElectronicMarin = 90,
    /// The company number of RalinkTechnology.
    kBluetoothCompanyIdentiferRalinkTechnology = 91,
    /// The company number of BelkinInternational.
    kBluetoothCompanyIdentiferBelkinInternational = 92,
    /// The company number of RealtekSemiconductor.
    kBluetoothCompanyIdentiferRealtekSemiconductor = 93,
    /// The company number of StonestreetOne.
    kBluetoothCompanyIdentiferStonestreetOne = 94,
    /// The company number of Wicentric.
    kBluetoothCompanyIdentiferWicentric = 95,
    /// The company number of RivieraWaves.
    kBluetoothCompanyIdentiferRivieraWaves = 96,
    /// The company number of RDAMicroelectronics.
    kBluetoothCompanyIdentiferRDAMicroelectronics = 97,
    /// The company number of GibsonGuitars.
    kBluetoothCompanyIdentiferGibsonGuitars = 98,
    /// The company number of MiCommand.
    kBluetoothCompanyIdentiferMiCommand = 99,
    /// The company number of BandXIInternational.
    kBluetoothCompanyIdentiferBandXIInternational = 100,
    /// The company number of HewlettPackard.
    kBluetoothCompanyIdentiferHewlettPackard = 101,
    /// The company number of 9SolutionsOy.
    kBluetoothCompanyIdentifer9SolutionsOy = 102,
    /// The company number of GNNetcom.
    kBluetoothCompanyIdentiferGNNetcom = 103,
    /// The company number of GeneralMotors.
    kBluetoothCompanyIdentiferGeneralMotors = 104,
    /// The company number of AAndDEngineering.
    kBluetoothCompanyIdentiferAAndDEngineering = 105,
    /// The company number of MindTree.
    kBluetoothCompanyIdentiferMindTree = 106,
    /// The company number of PolarElectroOY.
    kBluetoothCompanyIdentiferPolarElectroOY = 107,
    /// The company number of BeautifulEnterprise.
    kBluetoothCompanyIdentiferBeautifulEnterprise = 108,
    /// The company number of BriarTek.
    kBluetoothCompanyIdentiferBriarTek = 109,
    /// The company number of SummitDataCommunications.
    kBluetoothCompanyIdentiferSummitDataCommunications = 110,
    /// The company number of SoundID.
    kBluetoothCompanyIdentiferSoundID = 111,
    /// The company number of Monster.
    kBluetoothCompanyIdentiferMonster = 112,
    /// The company number of ConnectBlueAB.
    kBluetoothCompanyIdentiferConnectBlueAB = 113,
    /// The company number of ShangHaiSuperSmartElectronics.
    kBluetoothCompanyIdentiferShangHaiSuperSmartElectronics = 114,
    /// The company number of GroupSense.
    kBluetoothCompanyIdentiferGroupSense = 115,
    /// The company number of Zomm.
    kBluetoothCompanyIdentiferZomm = 116,
    /// The company number of SamsungElectronics.
    kBluetoothCompanyIdentiferSamsungElectronics = 117,
    /// The company number of CreativeTechnology.
    kBluetoothCompanyIdentiferCreativeTechnology = 118,
    /// The company number of LairdTechnologies.
    kBluetoothCompanyIdentiferLairdTechnologies = 119,
    /// The company number of Nike.
    kBluetoothCompanyIdentiferNike = 120,
    /// The company number of LessWire.
    kBluetoothCompanyIdentiferLessWire = 121,
    /// The company number of MStarTechnologies.
    kBluetoothCompanyIdentiferMStarTechnologies = 122,
    /// The company number of HanlynnTechnologies.
    kBluetoothCompanyIdentiferHanlynnTechnologies = 123,
    /// The company number of AAndRCambridge.
    kBluetoothCompanyIdentiferAAndRCambridge = 124,
    /// The company number of SeersTechnology.
    kBluetoothCompanyIdentiferSeersTechnology = 125,
    /// The company number of SportsTrackingTechnologies.
    kBluetoothCompanyIdentiferSportsTrackingTechnologies = 126,
    /// The company number of AutonetMobile.
    kBluetoothCompanyIdentiferAutonetMobile = 127,
    /// The company number of DeLormePublishingCompany.
    kBluetoothCompanyIdentiferDeLormePublishingCompany = 128,
    /// The company number of WuXiVimicro.
    kBluetoothCompanyIdentiferWuXiVimicro = 129,
    /// The company number of SennheiserCommunications.
    kBluetoothCompanyIdentiferSennheiserCommunications = 130,
    /// The company number of TimeKeepingSystems.
    kBluetoothCompanyIdentiferTimeKeepingSystems = 131,
    /// The company number of LudusHelsinki.
    kBluetoothCompanyIdentiferLudusHelsinki = 132,
    /// The company number of BlueRadios.
    kBluetoothCompanyIdentiferBlueRadios = 133,
    /// The company number of Equinux.
    kBluetoothCompanyIdentiferEquinux = 134,
    /// The company number of GarminInternational.
    kBluetoothCompanyIdentiferGarminInternational = 135,
    /// The company number of Ecotest.
    kBluetoothCompanyIdentiferEcotest = 136,
    /// The company number of GNResound.
    kBluetoothCompanyIdentiferGNResound = 137,
    /// The company number of Jawbone.
    kBluetoothCompanyIdentiferJawbone = 138,
    /// The company number of TopconPositioningSystems.
    kBluetoothCompanyIdentiferTopconPositioningSystems = 139,
    /// The company number of Gimbal.
    kBluetoothCompanyIdentiferGimbal = 140,
    /// The company number of ZscanSoftware.
    kBluetoothCompanyIdentiferZscanSoftware = 141,
    /// The company number of Quintic.
    kBluetoothCompanyIdentiferQuintic = 142,
    /// The company number of TelitWirelessSolutions.
    kBluetoothCompanyIdentiferTelitWirelessSolutions = 143,
    /// The company number of FunaiElectric.
    kBluetoothCompanyIdentiferFunaiElectric = 144,
    /// The company number of AdvancedPANMOBILSystems.
    kBluetoothCompanyIdentiferAdvancedPANMOBILSystems = 145,
    /// The company number of ThinkOptics.
    kBluetoothCompanyIdentiferThinkOptics = 146,
    /// The company number of UniversalElectriconics.
    kBluetoothCompanyIdentiferUniversalElectriconics = 147,
    /// The company number of AirohaTechnology.
    kBluetoothCompanyIdentiferAirohaTechnology = 148,
    /// The company number of NECLightning.
    kBluetoothCompanyIdentiferNECLightning = 149,
    /// The company number of ODMTechnology.
    kBluetoothCompanyIdentiferODMTechnology = 150,
    /// The company number of ConnecteDevice.
    kBluetoothCompanyIdentiferConnecteDevice = 151,
    /// The company number of Zero1TV.
    kBluetoothCompanyIdentiferZero1TV = 152,
    /// The company number of ITechDynamicGlobalDistribution.
    kBluetoothCompanyIdentiferITechDynamicGlobalDistribution = 153,
    /// The company number of Alpwise.
    kBluetoothCompanyIdentiferAlpwise = 154,
    /// The company number of JiangsuToppowerAutomotiveElectronics.
    kBluetoothCompanyIdentiferJiangsuToppowerAutomotiveElectronics = 155,
    /// The company number of Colorfy.
    kBluetoothCompanyIdentiferColorfy = 156,
    /// The company number of Geoforce.
    kBluetoothCompanyIdentiferGeoforce = 157,
    /// The company number of Bose.
    kBluetoothCompanyIdentiferBose = 158,
    /// The company number of SuuntoOy.
    kBluetoothCompanyIdentiferSuuntoOy = 159,
    /// The company number of KensingtonComputerProductsGroup.
    kBluetoothCompanyIdentiferKensingtonComputerProductsGroup = 160,
    /// The company number of SRMedizinelektronik.
    kBluetoothCompanyIdentiferSRMedizinelektronik = 161,
    /// The company number of Vertu.
    kBluetoothCompanyIdentiferVertu = 162,
    /// The company number of MetaWatch.
    kBluetoothCompanyIdentiferMetaWatch = 163,
    /// The company number of Linak.
    kBluetoothCompanyIdentiferLinak = 164,
    /// The company number of OTLDynamics.
    kBluetoothCompanyIdentiferOTLDynamics = 165,
    /// The company number of PandaOcean.
    kBluetoothCompanyIdentiferPandaOcean = 166,
    /// The company number of Visteon.
    kBluetoothCompanyIdentiferVisteon = 167,
    /// The company number of ARPDevicesUnlimited.
    kBluetoothCompanyIdentiferARPDevicesUnlimited = 168,
    /// The company number of MagnetiMarelli.
    kBluetoothCompanyIdentiferMagnetiMarelli = 169,
    /// The company number of CaenRFID.
    kBluetoothCompanyIdentiferCaenRFID = 170,
    /// The company number of IngenieurSystemgruppeZahn.
    kBluetoothCompanyIdentiferIngenieurSystemgruppeZahn = 171,
    /// The company number of GreenThrottleGames.
    kBluetoothCompanyIdentiferGreenThrottleGames = 172,
    /// The company number of PeterSystemtechnik.
    kBluetoothCompanyIdentiferPeterSystemtechnik = 173,
    /// The company number of Omegawave.
    kBluetoothCompanyIdentiferOmegawave = 174,
    /// The company number of Cinetix.
    kBluetoothCompanyIdentiferCinetix = 175,
    /// The company number of PassifSemiconductor.
    kBluetoothCompanyIdentiferPassifSemiconductor = 176,
    /// The company number of SarisCyclingGroup.
    kBluetoothCompanyIdentiferSarisCyclingGroup = 177,
    /// The company number of Bekey.
    kBluetoothCompanyIdentiferBekey = 178,
    /// The company number of ClarinoxTechnologies.
    kBluetoothCompanyIdentiferClarinoxTechnologies = 179,
    /// The company number of BDETechnology.
    kBluetoothCompanyIdentiferBDETechnology = 180,
    /// The company number of SwirlNetworks.
    kBluetoothCompanyIdentiferSwirlNetworks = 181,
    /// The company number of MesoInternational.
    kBluetoothCompanyIdentiferMesoInternational = 182,
    /// The company number of TreLab.
    kBluetoothCompanyIdentiferTreLab = 183,
    /// The company number of QualcommInnovationCenter.
    kBluetoothCompanyIdentiferQualcommInnovationCenter = 184,
    /// The company number of JohnsonControls.
    kBluetoothCompanyIdentiferJohnsonControls = 185,
    /// The company number of StarkeyLaboratories.
    kBluetoothCompanyIdentiferStarkeyLaboratories = 186,
    /// The company number of SPowerElectronics.
    kBluetoothCompanyIdentiferSPowerElectronics = 187,
    /// The company number of AceSensor.
    kBluetoothCompanyIdentiferAceSensor = 188,
    /// The company number of Aplix.
    kBluetoothCompanyIdentiferAplix = 189,
    /// The company number of AAMPofAmerica.
    kBluetoothCompanyIdentiferAAMPofAmerica = 190,
    /// The company number of StalmartTechnology.
    kBluetoothCompanyIdentiferStalmartTechnology = 191,
    /// The company number of AMICCOMElectronics.
    kBluetoothCompanyIdentiferAMICCOMElectronics = 192,
    /// The company number of ShenzhenExcelsecuDataTechnology.
    kBluetoothCompanyIdentiferShenzhenExcelsecuDataTechnology = 193,
    /// The company number of Geneq.
    kBluetoothCompanyIdentiferGeneq = 194,
    /// The company number of Adidas.
    kBluetoothCompanyIdentiferAdidas = 195,
    /// The company number of LGElectronics.
    kBluetoothCompanyIdentiferLGElectronics = 196,
    /// The company number of OnsetComputer.
    kBluetoothCompanyIdentiferOnsetComputer = 197,
    /// The company number of SelflyBV.
    kBluetoothCompanyIdentiferSelflyBV = 198,
    /// The company number of Quupa.
    kBluetoothCompanyIdentiferQuupa = 199,
    /// The company number of GeLo.
    kBluetoothCompanyIdentiferGeLo = 200,
    /// The company number of Evluma.
    kBluetoothCompanyIdentiferEvluma = 201,
    /// The company number of MC10.
    kBluetoothCompanyIdentiferMC10 = 202,
    /// The company number of BinauricSE.
    kBluetoothCompanyIdentiferBinauricSE = 203,
    /// The company number of BeatsElectronics.
    kBluetoothCompanyIdentiferBeatsElectronics = 204,
    /// The company number of MicrochipTechnology.
    kBluetoothCompanyIdentiferMicrochipTechnology = 205,
    /// The company number of ElgatoSystems.
    kBluetoothCompanyIdentiferElgatoSystems = 206,
    /// The company number of ARCHOS.
    kBluetoothCompanyIdentiferARCHOS = 207,
    /// The company number of Dexcom.
    kBluetoothCompanyIdentiferDexcom = 208,
    /// The company number of PolarElectroEurope.
    kBluetoothCompanyIdentiferPolarElectroEurope = 209,
    /// The company number of DialogSemiconductor.
    kBluetoothCompanyIdentiferDialogSemiconductor = 210,
    /// The company number of TaixingbangTechnology.
    kBluetoothCompanyIdentiferTaixingbangTechnology = 211,
    /// The company number of Kawantech.
    kBluetoothCompanyIdentiferKawantech = 212,
    /// The company number of AustcoCommunicationsSystems.
    kBluetoothCompanyIdentiferAustcoCommunicationsSystems = 213,
    /// The company number of TimexGroup.
    kBluetoothCompanyIdentiferTimexGroup = 214,
    /// The company number of QualcommTechnologies.
    kBluetoothCompanyIdentiferQualcommTechnologies = 215,
    /// The company number of QualcommConnectedExperiences.
    kBluetoothCompanyIdentiferQualcommConnectedExperiences = 216,
    /// The company number of VoyetraTurtleBeach.
    kBluetoothCompanyIdentiferVoyetraTurtleBeach = 217,
    /// The company number of txtrGMBH.
    kBluetoothCompanyIdentifertxtrGMBH = 218,
    /// The company number of Biosentronics.
    kBluetoothCompanyIdentiferBiosentronics = 219,
    /// The company number of ProctorAndGamble.
    kBluetoothCompanyIdentiferProctorAndGamble = 220,
    /// The company number of Hosiden.
    kBluetoothCompanyIdentiferHosiden = 221,
    /// The company number of Musik.
    kBluetoothCompanyIdentiferMusik = 222,
    /// The company number of MisfitWearables.
    kBluetoothCompanyIdentiferMisfitWearables = 223,
    /// The company number of Google.
    kBluetoothCompanyIdentiferGoogle = 224,
    /// The company number of Danlers.
    kBluetoothCompanyIdentiferDanlers = 225,
    /// The company number of Semilink.
    kBluetoothCompanyIdentiferSemilink = 226,
    /// The company number of InMusicBrands.
    kBluetoothCompanyIdentiferInMusicBrands = 227,
    /// The company number of LSResearch.
    kBluetoothCompanyIdentiferLSResearch = 228,
    /// The company number of EdenSoftwareConsultants.
    kBluetoothCompanyIdentiferEdenSoftwareConsultants = 229,
    /// The company number of Freshtemp.
    kBluetoothCompanyIdentiferFreshtemp = 230,
    /// The company number of KSTechnologies.
    kBluetoothCompanyIdentiferKSTechnologies = 231,
    /// The company number of ACTSTechnologies.
    kBluetoothCompanyIdentiferACTSTechnologies = 232,
    /// The company number of VtrackSystems.
    kBluetoothCompanyIdentiferVtrackSystems = 233,
    /// The company number of NielsenKellerman.
    kBluetoothCompanyIdentiferNielsenKellerman = 234,
    /// The company number of ServerTechnology.
    kBluetoothCompanyIdentiferServerTechnology = 235,
    /// The company number of BioResearchAssociates.
    kBluetoothCompanyIdentiferBioResearchAssociates = 236,
    /// The company number of JollyLogic.
    kBluetoothCompanyIdentiferJollyLogic = 237,
    /// The company number of AboveAverageOutcomes.
    kBluetoothCompanyIdentiferAboveAverageOutcomes = 238,
    /// The company number of Bitsplitters.
    kBluetoothCompanyIdentiferBitsplitters = 239,
    /// The company number of PayPal.
    kBluetoothCompanyIdentiferPayPal = 240,
    /// The company number of WitronTechnology.
    kBluetoothCompanyIdentiferWitronTechnology = 241,
    /// The company number of MorseProject.
    kBluetoothCompanyIdentiferMorseProject = 242,
    /// The company number of KentDisplays.
    kBluetoothCompanyIdentiferKentDisplays = 243,
    /// The company number of Nautilus.
    kBluetoothCompanyIdentiferNautilus = 244,
    /// The company number of Smartifier.
    kBluetoothCompanyIdentiferSmartifier = 245,
    /// The company number of Elcometer.
    kBluetoothCompanyIdentiferElcometer = 246,
    /// The company number of VSNTechnologies.
    kBluetoothCompanyIdentiferVSNTechnologies = 247,
    /// The company number of AceUni.
    kBluetoothCompanyIdentiferAceUni = 248,
    /// The company number of StickNFind.
    kBluetoothCompanyIdentiferStickNFind = 249,
    /// The company number of CrystalCode.
    kBluetoothCompanyIdentiferCrystalCode = 250,
    /// The company number of KOUKAMM.
    kBluetoothCompanyIdentiferKOUKAMM = 251,
    /// The company number of Delphi.
    kBluetoothCompanyIdentiferDelphi = 252,
    /// The company number of ValenceTech.
    kBluetoothCompanyIdentiferValenceTech = 253,
    /// The company number of StanleyBlackAndDecker.
    kBluetoothCompanyIdentiferStanleyBlackAndDecker = 254,
    /// The company number of TypeProducts.
    kBluetoothCompanyIdentiferTypeProducts = 255,
    /// The company number of TomTomInternational.
    kBluetoothCompanyIdentiferTomTomInternational = 256,
    /// The company number of FuGoo.
    kBluetoothCompanyIdentiferFuGoo = 257,
    /// The company number of Keiser.
    kBluetoothCompanyIdentiferKeiser = 258,
    /// The company number of BangAndOlufson.
    kBluetoothCompanyIdentiferBangAndOlufson = 259,
    /// The company number of PLUSLocationSystems.
    kBluetoothCompanyIdentiferPLUSLocationSystems = 260,
    /// The company number of UbiquitousComputingTechnology.
    kBluetoothCompanyIdentiferUbiquitousComputingTechnology = 261,
    /// The company number of InnovativeYachtterSolutions.
    kBluetoothCompanyIdentiferInnovativeYachtterSolutions = 262,
    /// The company number of WilliamDemantHolding.
    kBluetoothCompanyIdentiferWilliamDemantHolding = 263,
    /// The company number of InteropIdentifier.
    kBluetoothCompanyIdentiferInteropIdentifier = 65535
};

enum {
    /// The bit of a device's class for limited discoverable mode.
    kBluetoothServiceClassMajorLimitedDiscoverableMode = 1,
    /// The bit of a device's class for reserved1.
    kBluetoothServiceClassMajorReserved1 = 2,
    /// The bit of a device's class for reserved2.
    kBluetoothServiceClassMajorReserved2 = 4,
    /// The bit of a device's class for positioning.
    kBluetoothServiceClassMajorPositioning = 8,
    /// The bit of a device's class for networking.
    kBluetoothServiceClassMajorNetworking = 16,
    /// The bit of a device's class for rendering.
    kBluetoothServiceClassMajorRendering = 32,
    /// The bit of a device's class for capturing.
    kBluetoothServiceClassMajorCapturing = 64,
    /// The bit of a device's class for object transfer.
    kBluetoothServiceClassMajorObjectTransfer = 128,
    /// The bit of a device's class for audio.
    kBluetoothServiceClassMajorAudio = 256,
    /// The bit of a device's class for telephony.
    kBluetoothServiceClassMajorTelephony = 512,
    /// The bit of a device's class for information.
    kBluetoothServiceClassMajorInformation = 1024,
    /// The bit of a device's class for any.
    kBluetoothServiceClassMajorAny = '****',
    /// The bit of a device's class for none.
    kBluetoothServiceClassMajorNone = 'none',
    /// The bit of a device's class for end.
    kBluetoothServiceClassMajorEnd
};

enum {
    kBluetoothDeviceClassMajorMiscellaneous = 0,
    kBluetoothDeviceClassMajorComputer = 1,
    kBluetoothDeviceClassMajorPhone = 2,
    kBluetoothDeviceClassMajorLANAccessPoint = 3,
    kBluetoothDeviceClassMajorAudio = 4,
    kBluetoothDeviceClassMajorPeripheral = 5,
    kBluetoothDeviceClassMajorImaging = 6,
    kBluetoothDeviceClassMajorWearable = 7,
    kBluetoothDeviceClassMajorToy = 8,
    kBluetoothDeviceClassMajorHealth = 9,
    kBluetoothDeviceClassMajorUnclassified = 31,
    kBluetoothDeviceClassMajorAny = '****',
    kBluetoothDeviceClassMajorNone = 'none',
    kBluetoothDeviceClassMajorEnd
};

enum {
    kBluetoothDeviceClassMinorComputerUnclassified = 0,
    kBluetoothDeviceClassMinorComputerDesktopWorkstation = 1,
    kBluetoothDeviceClassMinorComputerServer = 2,
    kBluetoothDeviceClassMinorComputerLaptop = 3,
    kBluetoothDeviceClassMinorComputerHandheld = 4,
    kBluetoothDeviceClassMinorComputerPalmSized = 5,
    kBluetoothDeviceClassMinorComputerWearable = 6,
    kBluetoothDeviceClassMinorPhoneUnclassified = 0,
    kBluetoothDeviceClassMinorPhoneCellular = 1,
    kBluetoothDeviceClassMinorPhoneCordless = 2,
    kBluetoothDeviceClassMinorPhoneSmartPhone = 3,
    kBluetoothDeviceClassMinorPhoneWiredModemOrVoiceGateway = 4,
    kBluetoothDeviceClassMinorPhoneCommonISDNAccess = 5,
    kBluetoothDeviceClassMinorAudioUnclassified = 0,
    kBluetoothDeviceClassMinorAudioHeadset = 1,
    kBluetoothDeviceClassMinorAudioHandsFree = 2,
    kBluetoothDeviceClassMinorAudioReserved1 = 3,
    kBluetoothDeviceClassMinorAudioMicrophone = 4,
    kBluetoothDeviceClassMinorAudioLoudspeaker = 5,
    kBluetoothDeviceClassMinorAudioHeadphones = 6,
    kBluetoothDeviceClassMinorAudioPortable = 7,
    kBluetoothDeviceClassMinorAudioCar = 8,
    kBluetoothDeviceClassMinorAudioSetTopBox = 9,
    kBluetoothDeviceClassMinorAudioHiFi = 10,
    kBluetoothDeviceClassMinorAudioVCR = 11,
    kBluetoothDeviceClassMinorAudioVideoCamera = 12,
    kBluetoothDeviceClassMinorAudioCamcorder = 13,
    kBluetoothDeviceClassMinorAudioVideoMonitor = 14,
    kBluetoothDeviceClassMinorAudioVideoDisplayAndLoudspeaker = 15,
    kBluetoothDeviceClassMinorAudioVideoConferencing = 16,
    kBluetoothDeviceClassMinorAudioReserved2 = 17,
    kBluetoothDeviceClassMinorAudioGamingToy = 18,
    kBluetoothDeviceClassMinorPeripheral1Keyboard = 16,
    kBluetoothDeviceClassMinorPeripheral1Pointing = 32,
    kBluetoothDeviceClassMinorPeripheral1Combo = 48,
    kBluetoothDeviceClassMinorPeripheral2Unclassified = 0,
    kBluetoothDeviceClassMinorPeripheral2Joystick = 1,
    kBluetoothDeviceClassMinorPeripheral2Gamepad = 2,
    kBluetoothDeviceClassMinorPeripheral2RemoteControl = 3,
    kBluetoothDeviceClassMinorPeripheral2SensingDevice = 4,
    kBluetoothDeviceClassMinorPeripheral2DigitizerTablet = 5,
    kBluetoothDeviceClassMinorPeripheral2CardReader = 6,
    kBluetoothDeviceClassMinorPeripheral2DigitalPen = 7,
    kBluetoothDeviceClassMinorPeripheral2HandheldScanner = 8,
    kBluetoothDeviceClassMinorPeripheral2GesturalInputDevice = 9,
    kBluetoothDeviceClassMinorPeripheral2AnyPointing = 'poin',
    kBluetoothDeviceClassMinorImaging1Display = 4,
    kBluetoothDeviceClassMinorImaging1Camera = 8,
    kBluetoothDeviceClassMinorImaging1Scanner = 16,
    kBluetoothDeviceClassMinorImaging1Printer = 32,
    kBluetoothDeviceClassMinorImaging2Unclassified = 0,
    kBluetoothDeviceClassMinorWearableWristWatch = 1,
    kBluetoothDeviceClassMinorWearablePager = 2,
    kBluetoothDeviceClassMinorWearableJacket = 3,
    kBluetoothDeviceClassMinorWearableHelmet = 4,
    kBluetoothDeviceClassMinorWearableGlasses = 5,
    kBluetoothDeviceClassMinorToyRobot = 1,
    kBluetoothDeviceClassMinorToyVehicle = 2,
    kBluetoothDeviceClassMinorToyDollActionFigure = 3,
    kBluetoothDeviceClassMinorToyController = 4,
    kBluetoothDeviceClassMinorToyGame = 5,
    kBluetoothDeviceClassMinorHealthUndefined = 0,
    kBluetoothDeviceClassMinorHealthBloodPressureMonitor = 1,
    kBluetoothDeviceClassMinorHealthThermometer = 2,
    kBluetoothDeviceClassMinorHealthScale = 3,
    kBluetoothDeviceClassMinorHealthGlucoseMeter = 4,
    kBluetoothDeviceClassMinorHealthPulseOximeter = 5,
    kBluetoothDeviceClassMinorHealthHeartRateMonitor = 6,
    kBluetoothDeviceClassMinorHealthDataDisplay = 7,
    kBluetoothDeviceClassMinorAny = '****',
    kBluetoothDeviceClassMinorNone = 'none',
    kBluetoothDeviceClassMinorEnd
};

enum {
    kBluetoothGAPAppearanceUnknown = 0,
    kBluetoothGAPAppearanceGenericPhone = 64,
    kBluetoothGAPAppearanceGenericComputer = 128,
    kBluetoothGAPAppearanceGenericWatch = 192,
    kBluetoothGAPAppearanceGenericClock = 256,
    kBluetoothGAPAppearanceGenericDisplay = 320,
    kBluetoothGAPAppearanceGenericRemoteControl = 384,
    kBluetoothGAPAppearanceGenericEyeGlasses = 448,
    kBluetoothGAPAppearanceGenericTag = 512,
    kBluetoothGAPAppearanceGenericKeyring = 576,
    kBluetoothGAPAppearanceGenericMediaPlayer = 640,
    kBluetoothGAPAppearanceGenericBarcodeScanner = 704,
    kBluetoothGAPAppearanceGenericThermometer = 768,
    kBluetoothGAPAppearanceGenericHeartrateSensor = 832,
    kBluetoothGAPAppearanceGenericBloodPressure = 896,
    kBluetoothGAPAppearanceGenericHumanInterfaceDevice = 960,
    kBluetoothGAPAppearanceHumanInterfaceDeviceKeyboard = 961,
    kBluetoothGAPAppearanceHumanInterfaceDeviceMouse = 962,
    kBluetoothGAPAppearanceHumanInterfaceDeviceJoystick = 963,
    kBluetoothGAPAppearanceHumanInterfaceDeviceGamepad = 964,
    kBluetoothGAPAppearanceHumanInterfaceDeviceDigitizerTablet = 965,
    kBluetoothGAPAppearanceHumanInterfaceDeviceCardReader = 966,
    kBluetoothGAPAppearanceHumanInterfaceDeviceDigitalPen = 967,
    kBluetoothGAPAppearanceHumanInterfaceDeviceBarcodeScanner = 968,
    kBluetoothGAPAppearanceGenericGlucoseMeter = 1024,
    kBluetoothGAPAppearanceGenericRunningWalkingSensor = 1088,
    kBluetoothGAPAppearanceGenericCycling = 1152
};

enum {
    kBluetoothL2CAPPSMSDP = 1,
    kBluetoothL2CAPPSMRFCOMM = 3,
    kBluetoothL2CAPPSMTCS_BIN = 5,
    kBluetoothL2CAPPSMTCS_BIN_Cordless = 7,
    kBluetoothL2CAPPSMBNEP = 15,
    kBluetoothL2CAPPSMHIDControl = 17,
    kBluetoothL2CAPPSMHIDInterrupt = 19,
    kBluetoothL2CAPPSMAVCTP = 23,
    kBluetoothL2CAPPSMAVDTP = 25,
    kBluetoothL2CAPPSMAVCTP_Browsing = 27,
    kBluetoothL2CAPPSMUID_C_Plane = 29,
    kBluetoothL2CAPPSMATT = 31,
    kBluetoothL2CAPPSMReservedStart = 1,
    kBluetoothL2CAPPSMReservedEnd = 4096,
    kBluetoothL2CAPPSMDynamicStart = 4097,
    kBluetoothL2CAPPSMAACP = 4097,
    kBluetoothL2CAPPSMD2D = 4111,
    kBluetoothL2CAPPSMDynamicEnd = 65535,
    kBluetoothL2CAPPSMNone = 0
};

enum {
    kBluetoothSDPUUID16Base = 0,
    kBluetoothSDPUUID16SDP = 1,
    kBluetoothSDPUUID16UDP = 2,
    kBluetoothSDPUUID16RFCOMM = 3,
    kBluetoothSDPUUID16TCP = 4,
    kBluetoothSDPUUID16TCSBIN = 5,
    kBluetoothSDPUUID16TCSAT = 6,
    kBluetoothSDPUUID16ATT = 7,
    kBluetoothSDPUUID16OBEX = 8,
    kBluetoothSDPUUID16IP = 9,
    kBluetoothSDPUUID16FTP = 10,
    kBluetoothSDPUUID16HTTP = 12,
    kBluetoothSDPUUID16WSP = 14,
    kBluetoothSDPUUID16BNEP = 15,
    kBluetoothSDPUUID16UPNP = 16,
    kBluetoothSDPUUID16HIDP = 17,
    kBluetoothSDPUUID16HardcopyControlChannel = 18,
    kBluetoothSDPUUID16HardcopyDataChannel = 20,
    kBluetoothSDPUUID16HardcopyNotification = 22,
    kBluetoothSDPUUID16AVCTP = 23,
    kBluetoothSDPUUID16AVDTP = 25,
    kBluetoothSDPUUID16CMPT = 27,
    kBluetoothSDPUUID16UDI_C_Plane = 29,
    kBluetoothSDPUUID16MCAPControlChannel = 30,
    kBluetoothSDPUUID16MCAPDataChannel = 31,
    kBluetoothSDPUUID16L2CAP = 256
};

/// The identifiers of services.
enum SDPServiceClasses {
    /// The identifier of the service service discovery server.
    kBluetoothSDPUUID16ServiceClassServiceDiscoveryServer = 4096,
    /// The identifier of the service browse group descriptor.
    kBluetoothSDPUUID16ServiceClassBrowseGroupDescriptor = 4097,
    /// The identifier of the service public browse group.
    kBluetoothSDPUUID16ServiceClassPublicBrowseGroup = 4098,
    /// The identifier of the service serial port.
    kBluetoothSDPUUID16ServiceClassSerialPort = 4353,
    /// The identifier of the service LAN access using PPP.
    kBluetoothSDPUUID16ServiceClassLANAccessUsingPPP = 4354,
    /// The identifier of the service dialup networking.
    kBluetoothSDPUUID16ServiceClassDialupNetworking = 4355,
    /// The identifier of the service ir MC sync.
    kBluetoothSDPUUID16ServiceClassIrMCSync = 4356,
    /// The identifier of the service OBEX object push.
    kBluetoothSDPUUID16ServiceClassOBEXObjectPush = 4357,
    /// The identifier of the service OBEX file transfer.
    kBluetoothSDPUUID16ServiceClassOBEXFileTransfer = 4358,
    /// The identifier of the service ir MC sync command.
    kBluetoothSDPUUID16ServiceClassIrMCSyncCommand = 4359,
    /// The identifier of the service headset.
    kBluetoothSDPUUID16ServiceClassHeadset = 4360,
    /// The identifier of the service cordless telephony.
    kBluetoothSDPUUID16ServiceClassCordlessTelephony = 4361,
    /// The identifier of the service audio source.
    kBluetoothSDPUUID16ServiceClassAudioSource = 4362,
    /// The identifier of the service audio sink.
    kBluetoothSDPUUID16ServiceClassAudioSink = 4363,
    /// The identifier of the service AV remote control target.
    kBluetoothSDPUUID16ServiceClassAVRemoteControlTarget = 4364,
    /// The identifier of the service advanced audio distribution.
    kBluetoothSDPUUID16ServiceClassAdvancedAudioDistribution = 4365,
    /// The identifier of the service AV remote control.
    kBluetoothSDPUUID16ServiceClassAVRemoteControl = 4366,
    /// The identifier of the service AV remote control controller.
    kBluetoothSDPUUID16ServiceClassAVRemoteControlController = 4367,
    /// The identifier of the service intercom.
    kBluetoothSDPUUID16ServiceClassIntercom = 4368,
    /// The identifier of the service fax.
    kBluetoothSDPUUID16ServiceClassFax = 4369,
    /// The identifier of the service headset audio gateway.
    kBluetoothSDPUUID16ServiceClassHeadsetAudioGateway = 4370,
    /// The identifier of the service WAP.
    kBluetoothSDPUUID16ServiceClassWAP = 4371,
    /// The identifier of the service WAP client.
    kBluetoothSDPUUID16ServiceClassWAPClient = 4372,
    /// The identifier of the service PANU.
    kBluetoothSDPUUID16ServiceClassPANU = 4373,
    /// The identifier of the service NAP.
    kBluetoothSDPUUID16ServiceClassNAP = 4374,
    /// The identifier of the service GN.
    kBluetoothSDPUUID16ServiceClassGN = 4375,
    /// The identifier of the service direct printing.
    kBluetoothSDPUUID16ServiceClassDirectPrinting = 4376,
    /// The identifier of the service reference printing.
    kBluetoothSDPUUID16ServiceClassReferencePrinting = 4377,
    /// The identifier of the service imaging.
    kBluetoothSDPUUID16ServiceClassImaging = 4378,
    /// The identifier of the service imaging responder.
    kBluetoothSDPUUID16ServiceClassImagingResponder = 4379,
    /// The identifier of the service imaging automatic archive.
    kBluetoothSDPUUID16ServiceClassImagingAutomaticArchive = 4380,
    /// The identifier of the service imaging referenced objects.
    kBluetoothSDPUUID16ServiceClassImagingReferencedObjects = 4381,
    /// The identifier of the service hands free.
    kBluetoothSDPUUID16ServiceClassHandsFree = 4382,
    /// The identifier of the service hands free audio gateway.
    kBluetoothSDPUUID16ServiceClassHandsFreeAudioGateway = 4383,
    /// The identifier of the service direct printing reference objects service.
    kBluetoothSDPUUID16ServiceClassDirectPrintingReferenceObjectsService = 4384,
    /// The identifier of the service reflected UI.
    kBluetoothSDPUUID16ServiceClassReflectedUI = 4385,
    /// The identifier of the service basic printing.
    kBluetoothSDPUUID16ServiceClassBasicPrinting = 4386,
    /// The identifier of the service printing status.
    kBluetoothSDPUUID16ServiceClassPrintingStatus = 4387,
    /// The identifier of the service human interface device service.
    kBluetoothSDPUUID16ServiceClassHumanInterfaceDeviceService = 4388,
    /// The identifier of the service hardcopy cable replacement.
    kBluetoothSDPUUID16ServiceClassHardcopyCableReplacement = 4389,
    /// The identifier of the service hcr_print.
    kBluetoothSDPUUID16ServiceClassHCR_Print = 4390,
    /// The identifier of the service hcr_scan.
    kBluetoothSDPUUID16ServiceClassHCR_Scan = 4391,
    /// The identifier of the service common ISDN access.
    kBluetoothSDPUUID16ServiceClassCommonISDNAccess = 4392,
    /// The identifier of the service video conferencing GW.
    kBluetoothSDPUUID16ServiceClassVideoConferencingGW = 4393,
    /// The identifier of the service UDI_MT.
    kBluetoothSDPUUID16ServiceClassUDI_MT = 4394,
    /// The identifier of the service UDI_TA.
    kBluetoothSDPUUID16ServiceClassUDI_TA = 4395,
    /// The identifier of the service audio video.
    kBluetoothSDPUUID16ServiceClassAudioVideo = 4396,
    /// The identifier of the service sim_access.
    kBluetoothSDPUUID16ServiceClassSIM_Access = 4397,
    /// The identifier of the service phonebook access_pce.
    kBluetoothSDPUUID16ServiceClassPhonebookAccess_PCE = 4398,
    /// The identifier of the service phonebook access_pse.
    kBluetoothSDPUUID16ServiceClassPhonebookAccess_PSE = 4399,
    /// The identifier of the service phonebook access.
    kBluetoothSDPUUID16ServiceClassPhonebookAccess = 4400,
    /// The identifier of the service headset_hs.
    kBluetoothSDPUUID16ServiceClassHeadset_HS = 4401,
    /// The identifier of the service message access server.
    kBluetoothSDPUUID16ServiceClassMessageAccessServer = 4402,
    /// The identifier of the service message notification server.
    kBluetoothSDPUUID16ServiceClassMessageNotificationServer = 4403,
    /// The identifier of the service message access profile.
    kBluetoothSDPUUID16ServiceClassMessageAccessProfile = 4404,
    /// The identifier of the service global navigation satellite system.
    kBluetoothSDPUUID16ServiceClassGlobalNavigationSatelliteSystem = 4405,
    /// The identifier of the service global navigation satellite system server.
    kBluetoothSDPUUID16ServiceClassGlobalNavigationSatelliteSystemServer = 4406,
    /// The identifier of the service pn p information.
    kBluetoothSDPUUID16ServiceClassPnPInformation = 4608,
    /// The identifier of the service generic networking.
    kBluetoothSDPUUID16ServiceClassGenericNetworking = 4609,
    /// The identifier of the service generic file transfer.
    kBluetoothSDPUUID16ServiceClassGenericFileTransfer = 4610,
    /// The identifier of the service generic audio.
    kBluetoothSDPUUID16ServiceClassGenericAudio = 4611,
    /// The identifier of the service generic telephony.
    kBluetoothSDPUUID16ServiceClassGenericTelephony = 4612,
    /// The identifier of the service video source.
    kBluetoothSDPUUID16ServiceClassVideoSource = 4867,
    /// The identifier of the service video sink.
    kBluetoothSDPUUID16ServiceClassVideoSink = 4868,
    /// The identifier of the service video distribution.
    kBluetoothSDPUUID16ServiceClassVideoDistribution = 4869,
    /// The identifier of the service health device.
    kBluetoothSDPUUID16ServiceClassHealthDevice = 5120,
    /// The identifier of the service health device source.
    kBluetoothSDPUUID16ServiceClassHealthDeviceSource = 5121,
    /// The identifier of the service health device sink.
    kBluetoothSDPUUID16ServiceClassHealthDeviceSink = 5122,
    /// The identifier of the service GATT.
    kBluetoothSDPUUID16ServiceClassGATT = 6145
};

/// The numbers of services' attributes.
enum SDPAttributeIdentifierCodes {
    /// The number of the attribute service record handle.
    kBluetoothSDPAttributeIdentifierServiceRecordHandle = 0,
    /// The number of the attribute service class ID list.
    kBluetoothSDPAttributeIdentifierServiceClassIDList = 1,
    /// The number of the attribute service record state.
    kBluetoothSDPAttributeIdentifierServiceRecordState = 2,
    /// The number of the attribute service ID.
    kBluetoothSDPAttributeIdentifierServiceID = 3,
    /// The number of the attribute protocol descriptor list.
    kBluetoothSDPAttributeIdentifierProtocolDescriptorList = 4,
    /// The number of the attribute browse group list.
    kBluetoothSDPAttributeIdentifierBrowseGroupList = 5,
    /// The number of the attribute language base attribute ID list.
    kBluetoothSDPAttributeIdentifierLanguageBaseAttributeIDList = 6,
    /// The number of the attribute service info time to live.
    kBluetoothSDPAttributeIdentifierServiceInfoTimeToLive = 7,
    /// The number of the attribute service availability.
    kBluetoothSDPAttributeIdentifierServiceAvailability = 8,
    /// The number of the attribute bluetooth profile descriptor list.
    kBluetoothSDPAttributeIdentifierBluetoothProfileDescriptorList = 9,
    /// The number of the attribute documentation URL.
    kBluetoothSDPAttributeIdentifierDocumentationURL = 10,
    /// The number of the attribute client executable URL.
    kBluetoothSDPAttributeIdentifierClientExecutableURL = 11,
    /// The number of the attribute icon URL.
    kBluetoothSDPAttributeIdentifierIconURL = 12,
    /// The number of the attribute additional protocols descriptor list.
    kBluetoothSDPAttributeIdentifierAdditionalProtocolsDescriptorList = 13,
    /// The number of the attribute version number list.
    kBluetoothSDPAttributeIdentifierVersionNumberList = 512,
    /// The number of the attribute service database state.
    kBluetoothSDPAttributeIdentifierServiceDatabaseState = 513,
    /// The number of the attribute group ID.
    kBluetoothSDPAttributeIdentifierGroupID = 512,
    /// The number of the attribute IP subnet.
    kBluetoothSDPAttributeIdentifierIPSubnet = 512,
    /// The number of the attribute HID release number.
    kBluetoothSDPAttributeIdentifierHIDReleaseNumber = 512,
    /// The number of the attribute HID parser version.
    kBluetoothSDPAttributeIdentifierHIDParserVersion = 513,
    /// The number of the attribute HID device subclass.
    kBluetoothSDPAttributeIdentifierHIDDeviceSubclass = 514,
    /// The number of the attribute HID country code.
    kBluetoothSDPAttributeIdentifierHIDCountryCode = 515,
    /// The number of the attribute HID virtual cable.
    kBluetoothSDPAttributeIdentifierHIDVirtualCable = 516,
    /// The number of the attribute HID reconnect initiate.
    kBluetoothSDPAttributeIdentifierHIDReconnectInitiate = 517,
    /// The number of the attribute HID descriptor list.
    kBluetoothSDPAttributeIdentifierHIDDescriptorList = 518,
    /// The number of the attribute HID lang ID base list.
    kBluetoothSDPAttributeIdentifierHIDLangIDBaseList = 519,
    /// The number of the attribute HIDSDP disable.
    kBluetoothSDPAttributeIdentifierHIDSDPDisable = 520,
    /// The number of the attribute HID battery power.
    kBluetoothSDPAttributeIdentifierHIDBatteryPower = 521,
    /// The number of the attribute HID remote wake.
    kBluetoothSDPAttributeIdentifierHIDRemoteWake = 522,
    /// The number of the attribute HID profile version.
    kBluetoothSDPAttributeIdentifierHIDProfileVersion = 523,
    /// The number of the attribute HID supervision timeout.
    kBluetoothSDPAttributeIdentifierHIDSupervisionTimeout = 524,
    /// The number of the attribute HID normally connectable.
    kBluetoothSDPAttributeIdentifierHIDNormallyConnectable = 525,
    /// The number of the attribute HID boot device.
    kBluetoothSDPAttributeIdentifierHIDBootDevice = 526,
    /// The number of the attribute HIDSSR host max latency.
    kBluetoothSDPAttributeIdentifierHIDSSRHostMaxLatency = 527,
    /// The number of the attribute HIDSSR host min timeout.
    kBluetoothSDPAttributeIdentifierHIDSSRHostMinTimeout = 528,
    /// The number of the attribute service version.
    kBluetoothSDPAttributeIdentifierServiceVersion = 768,
    /// The number of the attribute external network.
    kBluetoothSDPAttributeIdentifierExternalNetwork = 769,
    /// The number of the attribute network.
    kBluetoothSDPAttributeIdentifierNetwork = 769,
    /// The number of the attribute supported data stores list.
    kBluetoothSDPAttributeIdentifierSupportedDataStoresList = 769,
    /// The number of the attribute fax class1 support.
    kBluetoothSDPAttributeIdentifierFaxClass1Support = 770,
    /// The number of the attribute remote audio volume control.
    kBluetoothSDPAttributeIdentifierRemoteAudioVolumeControl = 770,
    /// The number of the attribute fax class2_0 support.
    kBluetoothSDPAttributeIdentifierFaxClass2_0Support = 771,
    /// The number of the attribute supporter formats list.
    kBluetoothSDPAttributeIdentifierSupporterFormatsList = 771,
    /// The number of the attribute fax class2 support.
    kBluetoothSDPAttributeIdentifierFaxClass2Support = 772,
    /// The number of the attribute audio feedback support.
    kBluetoothSDPAttributeIdentifierAudioFeedbackSupport = 773,
    /// The number of the attribute network address.
    kBluetoothSDPAttributeIdentifierNetworkAddress = 774,
    /// The number of the attribute WAP gateway.
    kBluetoothSDPAttributeIdentifierWAPGateway = 775,
    /// The number of the attribute homepage URL.
    kBluetoothSDPAttributeIdentifierHomepageURL = 776,
    /// The number of the attribute WAP stack type.
    kBluetoothSDPAttributeIdentifierWAPStackType = 777,
    /// The number of the attribute security description.
    kBluetoothSDPAttributeIdentifierSecurityDescription = 778,
    /// The number of the attribute net access type.
    kBluetoothSDPAttributeIdentifierNetAccessType = 779,
    /// The number of the attribute max net access rate.
    kBluetoothSDPAttributeIdentifierMaxNetAccessRate = 780,
    /// The number of the attribute supported capabilities.
    kBluetoothSDPAttributeIdentifierSupportedCapabilities = 784,
    /// The number of the attribute supported features.
    kBluetoothSDPAttributeIdentifierSupportedFeatures = 785,
    /// The number of the attribute supported functions.
    kBluetoothSDPAttributeIdentifierSupportedFunctions = 786,
    /// The number of the attribute total imaging data capacity.
    kBluetoothSDPAttributeIdentifierTotalImagingDataCapacity = 787,
    /// The number of the attribute service name.
    kBluetoothSDPAttributeIdentifierServiceName = 0,
    /// The number of the attribute service description.
    kBluetoothSDPAttributeIdentifierServiceDescription = 1,
    /// The number of the attribute provider name.
    kBluetoothSDPAttributeIdentifierProviderName = 2
};

/// The numbers of the attributes that say what a device is.
enum SDPAttributeDeviceIdentificationRecord {
    /// The number of the attribute service description, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierServiceDescription = 1,
    /// The number of the attribute documentation URL, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierDocumentationURL = 10,
    /// The number of the attribute client executable URL, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierClientExecutableURL = 11,
    /// The number of the attribute specification ID, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierSpecificationID = 512,
    /// The number of the attribute vendor ID, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierVendorID = 513,
    /// The number of the attribute product ID, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierProductID = 514,
    /// The number of the attribute version, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierVersion = 515,
    /// The number of the attribute primary record, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierPrimaryRecord = 516,
    /// The number of the attribute vendor ID source, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierVendorIDSource = 517,
    /// The number of the attribute reserved range start, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierReservedRangeStart = 518,
    /// The number of the attribute reserved range end, for what a device is.
    kBluetoothSDPAttributeDeviceIdentifierReservedRangeEnd = 767
};

/// The parameters of protocols.
enum ProtocolParameters {
    /// A parameter of a protocol: L2CAPPSM.
    kBluetoothSDPProtocolParameterL2CAPPSM = 1,
    /// A parameter of a protocol: RFCOMMChannel.
    kBluetoothSDPProtocolParameterRFCOMMChannel = 1,
    /// A parameter of a protocol: TCPPort.
    kBluetoothSDPProtocolParameterTCPPort = 1,
    /// A parameter of a protocol: UDPPort.
    kBluetoothSDPProtocolParameterUDPPort = 1,
    /// A parameter of a protocol: BNEPVersion.
    kBluetoothSDPProtocolParameterBNEPVersion = 1,
    /// A parameter of a protocol: BNEPSupportedNetworkPacketTypeList.
    kBluetoothSDPProtocolParameterBNEPSupportedNetworkPacketTypeList = 2
};

/// What a device can tell of itself.
enum BluetoothHCIExtendedInquiryResponseDataTypes {
    /// Says that the data is flags.
    kBluetoothHCIExtendedInquiryResponseDataTypeFlags = 1,
    /// Says that the data is 16 bit service class UUI ds with more available.
    kBluetoothHCIExtendedInquiryResponseDataType16BitServiceClassUUIDsWithMoreAvailable = 2,
    /// Says that the data is 16 bit service class UUI ds complete list.
    kBluetoothHCIExtendedInquiryResponseDataType16BitServiceClassUUIDsCompleteList = 3,
    /// Says that the data is 32 bit service class UUI ds with more available.
    kBluetoothHCIExtendedInquiryResponseDataType32BitServiceClassUUIDsWithMoreAvailable = 4,
    /// Says that the data is 32 bit service class UUI ds complete list.
    kBluetoothHCIExtendedInquiryResponseDataType32BitServiceClassUUIDsCompleteList = 5,
    /// Says that the data is 128 bit service class UUI ds with more available.
    kBluetoothHCIExtendedInquiryResponseDataType128BitServiceClassUUIDsWithMoreAvailable = 6,
    /// Says that the data is 128 bit service class UUI ds complete list.
    kBluetoothHCIExtendedInquiryResponseDataType128BitServiceClassUUIDsCompleteList = 7,
    /// Says that the data is shortened local name.
    kBluetoothHCIExtendedInquiryResponseDataTypeShortenedLocalName = 8,
    /// Says that the data is complete local name.
    kBluetoothHCIExtendedInquiryResponseDataTypeCompleteLocalName = 9,
    /// Says that the data is transmit power level.
    kBluetoothHCIExtendedInquiryResponseDataTypeTransmitPowerLevel = 10,
    /// Says that the data is SSPOOB class of device.
    kBluetoothHCIExtendedInquiryResponseDataTypeSSPOOBClassOfDevice = 13,
    /// Says that the data is SSPOOB simple pairing hash c.
    kBluetoothHCIExtendedInquiryResponseDataTypeSSPOOBSimplePairingHashC = 14,
    /// Says that the data is SSPOOB simple pairing randomizer r.
    kBluetoothHCIExtendedInquiryResponseDataTypeSSPOOBSimplePairingRandomizerR = 15,
    /// Says that the data is device ID.
    kBluetoothHCIExtendedInquiryResponseDataTypeDeviceID = 16,
    /// Says that the data is security manager TK value.
    kBluetoothHCIExtendedInquiryResponseDataTypeSecurityManagerTKValue = 16,
    /// Says that the data is security manager OOB flags.
    kBluetoothHCIExtendedInquiryResponseDataTypeSecurityManagerOOBFlags = 17,
    /// Says that the data is peripheral connection interval range.
    kBluetoothHCIExtendedInquiryResponseDataTypePeripheralConnectionIntervalRange = 18,
    /// Says that the data is service solicitation16 bit UUI ds.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceSolicitation16BitUUIDs = 20,
    /// Says that the data is service solicitation128 bit UUI ds.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceSolicitation128BitUUIDs = 21,
    /// Says that the data is service data.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceData = 22,
    /// Says that the data is public target address.
    kBluetoothHCIExtendedInquiryResponseDataTypePublicTargetAddress = 23,
    /// Says that the data is random target address.
    kBluetoothHCIExtendedInquiryResponseDataTypeRandomTargetAddress = 24,
    /// Says that the data is appearance.
    kBluetoothHCIExtendedInquiryResponseDataTypeAppearance = 25,
    /// Says that the data is advertising interval.
    kBluetoothHCIExtendedInquiryResponseDataTypeAdvertisingInterval = 26,
    /// Says that the data is LE bluetooth device address.
    kBluetoothHCIExtendedInquiryResponseDataTypeLEBluetoothDeviceAddress = 27,
    /// Says that the data is LE role.
    kBluetoothHCIExtendedInquiryResponseDataTypeLERole = 28,
    /// Says that the data is simple pairing hash.
    kBluetoothHCIExtendedInquiryResponseDataTypeSimplePairingHash = 29,
    /// Says that the data is simple pairing randomizer.
    kBluetoothHCIExtendedInquiryResponseDataTypeSimplePairingRandomizer = 30,
    /// Says that the data is service solicitation32 bit UUI ds.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceSolicitation32BitUUIDs = 31,
    /// Says that the data is service data32 bit UUID.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceData32BitUUID = 32,
    /// Says that the data is service data128 bit UUID.
    kBluetoothHCIExtendedInquiryResponseDataTypeServiceData128BitUUID = 33,
    /// Says that the data is secure connections confirmation value.
    kBluetoothHCIExtendedInquiryResponseDataTypeSecureConnectionsConfirmationValue = 34,
    /// Says that the data is secure connections random value.
    kBluetoothHCIExtendedInquiryResponseDataTypeSecureConnectionsRandomValue = 35,
    /// Says that the data is URI.
    kBluetoothHCIExtendedInquiryResponseDataTypeURI = 36,
    /// Says that the data is indoor positioning.
    kBluetoothHCIExtendedInquiryResponseDataTypeIndoorPositioning = 37,
    /// Says that the data is transport discovery data.
    kBluetoothHCIExtendedInquiryResponseDataTypeTransportDiscoveryData = 38,
    /// Says that the data is csis rsi data.
    kBluetoothHCIExtendedInquiryResponseDataTypeCsisRsiData = 46,
    /// Says that the data is 3 d information data.
    kBluetoothHCIExtendedInquiryResponseDataType3DInformationData = 61,
    /// Says that the data is manufacturer specific data.
    kBluetoothHCIExtendedInquiryResponseDataTypeManufacturerSpecificData = 255,
    /// Says that the data is slave connection interval range.
    kBluetoothHCIExtendedInquiryResponseDataTypeSlaveConnectionIntervalRange __attribute__((deprecated("No longer supported."))) = kBluetoothHCIExtendedInquiryResponseDataTypePeripheralConnectionIntervalRange
};

/// The versions of the commands.
enum BluetoothHCIVersions {
    /// Version 1.0b of Bluetooth.
    kBluetoothHCIVersionCoreSpecification1_0b = 0,
    /// Version 1.1 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification1_1 = 1,
    /// Version 1.2 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification1_2 = 2,
    /// Version 2.0EDR of Bluetooth.
    kBluetoothHCIVersionCoreSpecification2_0EDR = 3,
    /// Version 2.1EDR of Bluetooth.
    kBluetoothHCIVersionCoreSpecification2_1EDR = 4,
    /// Version 3.0HS of Bluetooth.
    kBluetoothHCIVersionCoreSpecification3_0HS = 5,
    /// Version 4.0 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification4_0 = 6,
    /// Version 4.1 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification4_1 = 7,
    /// Version 4.2 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification4_2 = 8,
    /// Version 5.0 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification5_0 = 9,
    /// Version 5.1 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification5_1 = 10,
    /// Version 5.2 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification5_2 = 11,
    /// Version 5.3 of Bluetooth.
    kBluetoothHCIVersionCoreSpecification5_3 = 12
};
typedef enum BluetoothHCIVersions BluetoothHCIVersions;

/// The versions of the link manager.
enum BluetoothLMPVersions {
    /// Version 1.0b of Bluetooth.
    kBluetoothLMPVersionCoreSpecification1_0b = 0,
    /// Version 1.1 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification1_1 = 1,
    /// Version 1.2 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification1_2 = 2,
    /// Version 2.0EDR of Bluetooth.
    kBluetoothLMPVersionCoreSpecification2_0EDR = 3,
    /// Version 2.1EDR of Bluetooth.
    kBluetoothLMPVersionCoreSpecification2_1EDR = 4,
    /// Version 3.0HS of Bluetooth.
    kBluetoothLMPVersionCoreSpecification3_0HS = 5,
    /// Version 4.0 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification4_0 = 6,
    /// Version 4.1 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification4_1 = 7,
    /// Version 4.2 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification4_2 = 8,
    /// Version 5.0 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification5_0 = 9,
    /// Version 5.1 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification5_1 = 10,
    /// Version 5.2 of Bluetooth.
    kBluetoothLMPVersionCoreSpecification5_2 = 11
};
typedef enum BluetoothLMPVersions BluetoothLMPVersions;

#ifdef __cplusplus
}
#endif
