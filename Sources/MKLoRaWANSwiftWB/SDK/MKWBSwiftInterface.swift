//
//  MKWBSwiftInterface.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 设备读取接口（对应 OC `MKWBInterface`）
public enum MKWBSwiftInterface {

    public static func wb_readDeviceModel(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_deviceModel,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    public static func wb_readFirmware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_firmware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    public static func wb_readHardware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_hardware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    public static func wb_readSoftware(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_software,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    public static func wb_readManufacturer(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_manufacturer,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    public static func wb_readMacAddress(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMacAddress, cmdFlag: "0015", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotorState(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotorState, cmdFlag: "0016", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTimeZone(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimeZone, cmdFlag: "0021", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readHeartbeatInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHeartbeatInterval, cmdFlag: "0022", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readIndicatorSettings(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readIndicatorSettings, cmdFlag: "0023", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readHallPowerOffStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHallPowerOffStatus, cmdFlag: "0025", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readShutdownPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readShutdownPayloadStatus, cmdFlag: "0026", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readThreeAxisWakeupConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisWakeupConditions, cmdFlag: "0028", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readThreeAxisMotionParameters(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisMotionParameters, cmdFlag: "0029", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readVibrationIntensity(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readVibrationIntensity, cmdFlag: "002a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBatteryVoltage(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBatteryVoltage, cmdFlag: "0040", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPCBAStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPCBAStatus, cmdFlag: "0041", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readSelftestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSelftestStatus, cmdFlag: "0042", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTemperature(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTemperature, cmdFlag: "0043", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLightIlluminationIntensity(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLightIlluminationIntensity, cmdFlag: "0044", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readAllCycleBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAllCycleBatteryInformation, cmdFlag: "0103", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLowPowerPrompt(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPrompt, cmdFlag: "0104", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLowPowerPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayloadStatus, cmdFlag: "0106", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLowPowerPayloadInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayloadInterval, cmdFlag: "0107", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readAutoPowerOnAfterCharging(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAutoPowerOnAfterCharging, cmdFlag: "0108", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readConnectationNeedPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readConnectationNeedPassword, cmdFlag: "0200", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPassword, cmdFlag: "0201", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBroadcastTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBroadcastTimeout, cmdFlag: "0202", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBeaconStatus, cmdFlag: "0203", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readAdvInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAdvInterval, cmdFlag: "0204", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTxPower(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTxPower, cmdFlag: "0205", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readDeviceName(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDeviceName, cmdFlag: "0206", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readWorkMode(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWorkMode, cmdFlag: "0300", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readStandbyModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readStandbyModePositioningStrategy, cmdFlag: "0310", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPeriodicModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModePositioningStrategy, cmdFlag: "0320", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPeriodicModeReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModeReportInterval, cmdFlag: "0321", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTimingModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModePositioningStrategy, cmdFlag: "0330", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTimingModeReportingTimePoint(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModeReportingTimePoint, cmdFlag: "0331", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsNotifyEventOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsNotifyEventOnStart, cmdFlag: "0340", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsFixOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsFixOnStart, cmdFlag: "0341", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModePosStrategyOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnStart, cmdFlag: "0342", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeNumberOfFixOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnStart, cmdFlag: "0343", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsNotifyEventInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsNotifyEventInTrip, cmdFlag: "0350", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsFixInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsFixInTrip, cmdFlag: "0351", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModePosStrategyInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyInTrip, cmdFlag: "0352", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeReportIntervalInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalInTrip, cmdFlag: "0353", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsNotifyEventOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsNotifyEventOnEnd, cmdFlag: "0360", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsFixOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsFixOnEnd, cmdFlag: "0361", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModePosStrategyOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnEnd, cmdFlag: "0362", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeReportIntervalOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalOnEnd, cmdFlag: "0363", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnEnd, cmdFlag: "0364", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeTripEndTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeTripEndTimeout, cmdFlag: "0365", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readMotionModeEventsFixOnStationaryState(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEventsFixOnStationaryState, cmdFlag: "0370", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPosStrategyOnStationary(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPosStrategyOnStationary, cmdFlag: "0371", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readReportIntervalOnStationary(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readReportIntervalOnStationary, cmdFlag: "0372", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTimeSegmentedModeStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimeSegmentedModeStrategy, cmdFlag: "0380", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readTimeSegmentedModeTimePeriodSetting(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimeSegmentedModeTimePeriodSetting, cmdFlag: "0381", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readRssiFilterValue(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readRssiFilterValue, cmdFlag: "0401", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterRelationship, cmdFlag: "0402", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterTypeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterTypeStatus, cmdFlag: "0403", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByMacPreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacPreciseMatch, cmdFlag: "0410", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByMacReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacReverseFilter, cmdFlag: "0411", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterMACAddressList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterMACAddressList, cmdFlag: "0412", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByAdvNamePreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNamePreciseMatch, cmdFlag: "0418", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByAdvNameReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNameReverseFilter, cmdFlag: "0419", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Adv Name 过滤列表（多帧指令）
    public static func wb_readFilterAdvNameList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_custom,
                                                         commandData: "ee00041a00",
                                                         successBlock: { returnData in
            let contentList = (returnData["result"] as? [Data]) ?? []
            let advList = MKWBSwiftSDKDataAdopter.parseFilterAdvNameList(contentList)
            sucBlock(["msg": "success", "code": "1", "result": ["nameList": advList]])
        },
                                                         failureBlock: failedBlock)
    }

    public static func wb_readFilterByBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconStatus, cmdFlag: "0420", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMajorRange, cmdFlag: "0421", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMinorRange, cmdFlag: "0422", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconUUID, cmdFlag: "0423", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByUIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDStatus, cmdFlag: "0428", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByUIDNamespaceID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDNamespaceID, cmdFlag: "0429", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByUIDInstanceID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDInstanceID, cmdFlag: "042a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByURLStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLStatus, cmdFlag: "0430", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByURLContent(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLContent, cmdFlag: "0431", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByTLMStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMStatus, cmdFlag: "0438", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByTLMVersion(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMVersion, cmdFlag: "0439", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconStatus, cmdFlag: "0440", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconMajorRange, cmdFlag: "0441", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconMinorRange, cmdFlag: "0442", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconUUID, cmdFlag: "0443", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBXPAccFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPAccFilterStatus, cmdFlag: "0450", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBXPTHFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPTHFilterStatus, cmdFlag: "0458", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPDeviceInfoStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPDeviceInfoFilterStatus, cmdFlag: "0460", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBXPButtonFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPButtonFilterStatus, cmdFlag: "0468", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBXPButtonAlarmFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPButtonAlarmFilterStatus, cmdFlag: "0469", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByBXPTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPTagIDStatus, cmdFlag: "0470", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPreciseMatchTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPreciseMatchTagIDStatus, cmdFlag: "0471", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readReverseFilterTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readReverseFilterTagIDStatus, cmdFlag: "0472", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterBXPTagIDList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterBXPTagIDList, cmdFlag: "0473", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterBXPTofStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterBXPTofStatus, cmdFlag: "0478", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterBXPTofMfgCodeList(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterBXPTofMfgCodeList, cmdFlag: "0479", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirStatus, cmdFlag: "0480", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirDetectionStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDetectionStatus, cmdFlag: "0481", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirSensorSensitivity(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirSensorSensitivity, cmdFlag: "0482", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirDoorStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDoorStatus, cmdFlag: "0483", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirDelayResponseStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDelayResponseStatus, cmdFlag: "0484", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirMajorRange, cmdFlag: "0485", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByPirMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirMinorRange, cmdFlag: "0486", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByNanoBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByNanoBeaconStatus, cmdFlag: "0490", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByNanoBeaconAdvType(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByNanoBeaconAdvType, cmdFlag: "0491", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByNanoBeaconTriggerStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByNanoBeaconTriggerStatus, cmdFlag: "0492", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByOtherStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherStatus, cmdFlag: "04f8", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByOtherRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherRelationship, cmdFlag: "04f9", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readFilterByOtherConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherConditions, cmdFlag: "04fa", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanNetworkStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkStatus, cmdFlag: "0500", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanRegion(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanRegion, cmdFlag: "0501", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanModem(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanModem, cmdFlag: "0502", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanDEVEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVEUI, cmdFlag: "0503", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanAPPEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPEUI, cmdFlag: "0504", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanAPPKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPKEY, cmdFlag: "0505", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanDEVADDR(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVADDR, cmdFlag: "0506", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanAPPSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPSKEY, cmdFlag: "0507", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanNWKSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNWKSKEY, cmdFlag: "0508", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanADRACKLimit(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKLimit, cmdFlag: "050a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanADRACKDelay(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKDelay, cmdFlag: "050b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanCH(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanCH, cmdFlag: "0520", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanDR(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDR, cmdFlag: "0521", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanUplinkStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanUplinkStrategy, cmdFlag: "0522", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanDutyCycleStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDutyCycleStatus, cmdFlag: "0523", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanTimeSyncInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDevTimeSyncInterval, cmdFlag: "0540", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLorawanNetworkCheckInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkCheckInterval, cmdFlag: "0541", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readDeviceInfoPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDeviceInfoPayloadData, cmdFlag: "0550", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readHeartbeatPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHeartbeatPayloadData, cmdFlag: "0551", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readLowPowerPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayloadData, cmdFlag: "0552", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readEventPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readEventPayloadData, cmdFlag: "0554", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readPositioningPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPositioningPayloadData, cmdFlag: "0555", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGPSLimitPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSLimitPayloadData, cmdFlag: "055b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readDownlinkPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDownlinkPositioningStrategy, cmdFlag: "0600", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readManDownDetection(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetection, cmdFlag: "0670", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readManDownDetectionTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetectionTimeout, cmdFlag: "0671", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readManDownDetectionStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetectionStrategy, cmdFlag: "0672", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readManDownDetectionReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetectionReportInterval, cmdFlag: "0673", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readNotifyEventOnManDownStart(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnManDownStart, cmdFlag: "0674", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readNotifyEventOnManDownEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readNotifyEventOnManDownEnd, cmdFlag: "0675", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmTriggerMode(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1TriggerMode : .readAlarm2TriggerMode)
        let cmd = (alarmType == .alarm1 ? "0680" : "0690")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmExitTime(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ExitTime : .readAlarm2ExitTime)
        let cmd = (alarmType == .alarm1 ? "0681" : "0691")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmPositioningStrategy(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1PositioningStrategy : .readAlarm2PositioningStrategy)
        let cmd = (alarmType == .alarm1 ? "0682" : "0692")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmReportInterval(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ReportInterval : .readAlarm2ReportInterval)
        let cmd = (alarmType == .alarm1 ? "0683" : "0693")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmEventStart(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1EventStart : .readAlarm2EventStart)
        let cmd = (alarmType == .alarm1 ? "0684" : "0694")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmEventEnd(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1EventEnd : .readAlarm2EventEnd)
        let cmd = (alarmType == .alarm1 ? "0685" : "0695")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmReportingDataLogicWithType(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ReportingDataLogic : .readAlarm2ReportingDataLogic)
        let cmd = (alarmType == .alarm1 ? "0686" : "0696")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmExitByReportMaxCountWithType(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ExitByReportMaxCount : .readAlarm2ExitByReportMaxCount)
        let cmd = (alarmType == .alarm1 ? "0687" : "0697")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmExitByReportIntervalWithType(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ExitByReportInterval : .readAlarm2ExitByReportInterval)
        let cmd = (alarmType == .alarm1 ? "0688" : "0698")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmExitByAlarmMaxDurationWithType(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ExitByAlarmMaxDuration : .readAlarm2ExitByAlarmMaxDuration)
        let cmd = (alarmType == .alarm1 ? "0689" : "0699")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警参数（`alarmType` 区分报警 1 / 报警 2）
    public static func wb_readAlarmExitByAlarmReportIntervalWithType(_ alarmType: MKWBSwiftAlarmType,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1 ? .readAlarm1ExitByAlarmReportInterval : .readAlarm2ExitByAlarmReportInterval)
        let cmd = (alarmType == .alarm1 ? "068a" : "069a")
        readData(with: taskID, cmdFlag: cmd, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGpsLimitUploadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGpsLimitUploadStatus, cmdFlag: "0801", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readOutdoorBLEReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOutdoorBLEReportInterval, cmdFlag: "0808", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readOutdoorGPSReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOutdoorGPSReportInterval, cmdFlag: "0809", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBluetoothFixMechanism(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBluetoothFixMechanism, cmdFlag: "0820", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBlePositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningTimeout, cmdFlag: "0821", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBlePositioningNumberOfMac(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningNumberOfMac, cmdFlag: "0822", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBeaconVoltageReportInBleFix(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBeaconVoltageReportInBleFix, cmdFlag: "0823", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readBleFailureDateReport(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBleFailureDateReport, cmdFlag: "0824", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGPSFixPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSFixPositioningTimeout, cmdFlag: "0830", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGPSFixPDOP(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSFixPDOP, cmdFlag: "0831", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGPSFixExtraPositioningDuration(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSFixExtraPositioningDuration, cmdFlag: "0832", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public static func wb_readGPSGNSSStatelliteDataReportStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSGNSSStatelliteDataReportStatus, cmdFlag: "0833", sucBlock: sucBlock, failedBlock: failedBlock)
    }


    // MARK: - Private method

    private static func readData(with operationID: MKWBSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKWBSwiftCentralManager.shared.addTaskWithTaskID(operationID,
                                                        characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_custom,
                                                        commandData: commandString,
                                                        successBlock: sucBlock,
                                                        failureBlock: failedBlock)
    }
}
