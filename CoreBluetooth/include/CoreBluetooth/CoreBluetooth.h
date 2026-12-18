/*
 * CoreBluetooth: Bluetooth Low Energy as a central that scans for and
 * talks to peripherals, and as a peripheral that publishes services.
 * Written for this project from the framework's documented behavior.
 */
#import <CoreBluetooth/CBDefines.h>
#import <CoreBluetooth/CBError.h>
#import <CoreBluetooth/CBManager.h>
#import <CoreBluetooth/CBManagerAuthorization.h>
#import <CoreBluetooth/CBUUID.h>
#import <CoreBluetooth/CBAttribute.h>
#import <CoreBluetooth/CBPeer.h>
#import <CoreBluetooth/CBCentral.h>
#import <CoreBluetooth/CBService.h>
#import <CoreBluetooth/CBCharacteristic.h>
#import <CoreBluetooth/CBDescriptor.h>
#import <CoreBluetooth/CBATTRequest.h>
#import <CoreBluetooth/CBAdvertisementData.h>
#import <CoreBluetooth/CBL2CAPChannel.h>
#import <CoreBluetooth/CBPeripheral.h>
#import <CoreBluetooth/CBCentralManager.h>
#import <CoreBluetooth/CBCentralManagerConstants.h>
#import <CoreBluetooth/CBPeripheralManager.h>
#import <CoreBluetooth/CBPeripheralManagerConstants.h>
