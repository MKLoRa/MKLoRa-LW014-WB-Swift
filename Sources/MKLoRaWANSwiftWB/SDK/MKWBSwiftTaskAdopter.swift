//
//  MKWBSwiftTaskAdopter.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 协议数据解析（对应 OC `MKWBTaskAdopter`）
public enum MKWBSwiftTaskAdopter {

    // MARK: - Public method

    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        let readData = characteristic.value ?? Data()
        let uuid = characteristic.uuid
        if uuid == CBUUID(string: "2A24") {
            // 产品型号
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": tempString], operationID: .readDeviceModel)
        }
        if uuid == CBUUID(string: "2A26") {
            // firmware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": tempString], operationID: .readFirmware)
        }
        if uuid == CBUUID(string: "2A27") {
            // hardware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": tempString], operationID: .readHardware)
        }
        if uuid == CBUUID(string: "2A28") {
            // software
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": tempString], operationID: .readSoftware)
        }
        if uuid == CBUUID(string: "2A29") {
            // manufacturer
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": tempString], operationID: .readManufacturer)
        }
        if uuid == CBUUID(string: "AA00") {
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 12 {
                state = content.bleSubstring(from: 10, length: 2)
            }
            return dataParserGetDataSuccess(["state": state], operationID: .connectPassword)
        }
        if uuid == CBUUID(string: "AA02") {
            return parseCustomData(readData)
        }
        return [:]
    }

    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 2 else { return [:] }
        let headerString = readString.bleSubstring(from: 0, length: 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        guard headerString == "ed" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        guard readData.count == dataLen + 5 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 4)
        let content = readString.bleSubstring(from: 10, length: dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 12 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 4)
        if flag == "00" {
            // 读取
            let totalNum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 8, length: 2))
            let index = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 10, length: 2))
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 12, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var operationID: MKWBSwiftTaskOperationID = .default
            guard readData.count >= 7 + len else { return [:] }
            let subData = readData.subdata(in: 7..<(7 + len))
            let resultDic: [String: Any] = [
                MKWBSwiftTaskKey.totalNum: totalNum,
                MKWBSwiftTaskKey.totalIndex: index,
                MKWBSwiftTaskKey.content: subData,
            ]
            if cmd == "041a" {
                // 读取 Adv Name 过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID: operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKWBSwiftTaskOperationID = .default
            guard readString.count >= 12 else { return [:] }
            let content = readString.bleSubstring(from: 10, length: 2)
            let success = (content == "01")
            if cmd == "041a" {
                // 配置 Adv Name 过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID: operationID)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKWBSwiftTaskOperationID = .default
        var resultDic: [String: Any] = [:]
        switch cmd {
        case "0015":
            // 读取MAC地址
            let macAddress = [sub(content, 0, 2), sub(content, 2, 2), sub(content, 4, 2), sub(content, 6, 2), sub(content, 8, 2), sub(content, 10, 2)].joined(separator: ":").uppercased()
            resultDic = [
                "macAddress": macAddress,
            ]
            operationID = .readMacAddress
        case "0016":
            // 读取马达异常状态
            resultDic = [
                "state": dec(content),
            ]
            operationID = .readMotorState
        case "0021":
            // 读取时区
            resultDic = [
                "timeZone": signed(content),
            ]
            operationID = .readTimeZone
        case "0022":
            // 读取设备心跳间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readHeartbeatInterval
        case "0023":
            // 读取指示灯功能
            let indicatorSettings = MKWBSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            resultDic = [
                "indicatorSettings": indicatorSettings,
            ]
            operationID = .readIndicatorSettings
        case "0025":
            // 读取霍尔关机功能
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readHallPowerOffStatus
        case "0026":
            // 读取关机信息上报
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readShutdownPayloadStatus
        case "0028":
            // 读取三轴唤醒条件
            let threshold = dec(content, 0, 2)
            let duration = dec(content, 2, 2)
            resultDic = [
                "threshold": threshold,
                "duration": duration,
            ]
            operationID = .readThreeAxisWakeupConditions
        case "0029":
            // 读取运动检测判断
            let threshold = dec(content, 0, 2)
            let duration = dec(content, 2, 2)
            resultDic = [
                "threshold": threshold,
                "duration": duration,
            ]
            operationID = .readThreeAxisMotionParameters
        case "002a":
            // 读取马达震动强度
            let value = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count))
            var intensity = "0"
            if value >= 10 && value < 50 {
                intensity = "1"
            } else if value >= 50 && value < 80 {
                intensity = "2"
            } else if value >= 80 {
                intensity = "3"
            }
            resultDic = [
                "intensity": intensity,
            ]
            operationID = .readVibrationIntensity
        case "0040":
            // 读取电池电压
            resultDic = [
                "voltage": dec(content),
            ]
            operationID = .readBatteryVoltage
        case "0041":
            // 读取产测状态
            let status = dec(content)
            resultDic = [
                "status": status,
            ]
            operationID = .readPCBAStatus
        case "0042":
            // 读取自检故障原因
            resultDic = [
                "status": content,
            ]
            operationID = .readSelftestStatus
        case "0043":
            // 读取温度
            let temperature = signed(content)
            resultDic = [
                "temperature": temperature,
            ]
            operationID = .readTemperature
        case "0044":
            // 读取光照
            let intensity = dec(content)
            resultDic = [
                "intensity": intensity,
            ]
            operationID = .readLightIlluminationIntensity
        case "0103":
            // 读取所有周期电池电量消耗
            var index = 0
            let workTimes = dec(content, index, 8)
            index += 8
            let advCount = dec(content, index, 8)
            index += 8
            let blePostionTimes = dec(content, index, 8)
            index += 8
            let gpsPostionTimes = dec(content, index, 8)
            index += 8
            let axisWakeupTimes = dec(content, index, 8)
            index += 8
            let motorVibrationTimes = dec(content, index, 8)
            index += 8
            let redLightTimes = dec(content, index, 8)
            index += 8
            let greenLightTimes = dec(content, index, 8)
            index += 8
            let blueLightTimes = dec(content, index, 8)
            index += 8
            let alarm1TotalTime = dec(content, index, 8)
            index += 8
            let alarm2TotalTime = dec(content, index, 8)
            index += 8
            let motionStationaryTimes = dec(content, index, 8)
            index += 8
            let motionMovedTimes = dec(content, index, 8)
            index += 8
            let loraSendCount = dec(content, index, 8)
            index += 8
            let loraPowerConsumption = dec(content, index, 8)
            index += 8
            let batteryPower = dec(content, index, 8)
            index += 8
            resultDic = [
                "workTimes": workTimes,
                "advCount": advCount,
                "axisWakeupTimes": axisWakeupTimes,
                "blePostionTimes": blePostionTimes,
                "gpsPostionTimes": gpsPostionTimes,
                "motorVibrationTimes": motorVibrationTimes,
                "redLightTimes": redLightTimes,
                "greenLightTimes": greenLightTimes,
                "blueLightTimes": blueLightTimes,
                "alarm1TotalTime": alarm1TotalTime,
                "alarm2TotalTime": alarm2TotalTime,
                "motionStationaryTimes": motionStationaryTimes,
                "motionMovedTimes": motionMovedTimes,
                "loraSendCount": loraSendCount,
                "loraPowerConsumption": loraPowerConsumption,
                "batteryPower": batteryPower,
            ]
            operationID = .readAllCycleBatteryInformation
        case "0104":
            // 读取低电百分比
            resultDic = [
                "prompt": dec(content),
            ]
            operationID = .readLowPowerPrompt
        case "0106":
            // 读取低电触发心跳开关状态
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readLowPowerPayloadStatus
        case "0107":
            // 读取低电状态下低电信息包上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readLowPowerPayloadInterval
        case "0108":
            // 读取充电自动开机功能
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readAutoPowerOnAfterCharging
        case "0200":
            // 读取密码开关
            let need = is01(content)
            resultDic = [
                "need": need,
            ]
            operationID = .readConnectationNeedPassword
        case "0201":
            // 读取密码
            let passwordData = data.count >= 4 ? data.subdata(in: 4..<data.count) : Data()
            let password = String(data: passwordData, encoding: .utf8) ?? ""
            resultDic = [
                "password": password,
            ]
            operationID = .readPassword
        case "0202":
            // 读取广播超时时长
            resultDic = [
                "timeout": dec(content),
            ]
            operationID = .readBroadcastTimeout
        case "0203":
            // 读取Beacon模式开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBeaconStatus
        case "0204":
            // 读取广播间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAdvInterval
        case "0205":
            // 读取设备Tx Power
            let txPower = MKWBSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            resultDic = [
                "txPower": txPower,
            ]
            operationID = .readTxPower
        case "0206":
            // 读取设备广播名称
            let nameData = data.count >= 5 ? data.subdata(in: 5..<data.count) : Data()
            let deviceName = String(data: nameData, encoding: .utf8) ?? ""
            resultDic = [
                "deviceName": deviceName,
            ]
            operationID = .readDeviceName
        case "0300":
            // 读取工作模式
            let mode = dec(content)
            resultDic = [
                "mode": mode,
            ]
            operationID = .readWorkMode
        case "0310":
            // 读取待机模式定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readStandbyModePositioningStrategy
        case "0320":
            // 读取定期模式定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readPeriodicModePositioningStrategy
        case "0321":
            // 读取定期模式上报间隔
            let interval = dec(content)
            resultDic = [
                "interval": interval,
            ]
            operationID = .readPeriodicModeReportInterval
        case "0330":
            // 读取定时模式定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readTimingModePositioningStrategy
        case "0331":
            // 读取定时模式时间点
            let list = MKWBSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            resultDic = [
                "pointList": list,
            ]
            operationID = .readTimingModeReportingTimePoint
        case "0340":
            // 读取运动模式-运动开始事件信息开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsNotifyEventOnStart
        case "0341":
            // 读取运动模式-运动开始定位开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsFixOnStart
        case "0342":
            // 读取运动开始定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readMotionModePosStrategyOnStart
        case "0343":
            // 读取运动开始定位上报次数
            let number = dec(content)
            resultDic = [
                "number": number,
            ]
            operationID = .readMotionModeNumberOfFixOnStart
        case "0350":
            // 读取运动模式-运动中事件信息开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsNotifyEventInTrip
        case "0351":
            // 读取运动模式-运动中定位开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsFixInTrip
        case "0352":
            // 读取运动中定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readMotionModePosStrategyInTrip
        case "0353":
            // 读取运动中定位间隔
            let interval = dec(content)
            resultDic = [
                "interval": interval,
            ]
            operationID = .readMotionModeReportIntervalInTrip
        case "0360":
            // 读取运动模式-运动结束事件信息开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsNotifyEventOnEnd
        case "0361":
            // 读取运动模式-运动结束定位开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsFixOnEnd
        case "0362":
            // 读取运动结束定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readMotionModePosStrategyOnEnd
        case "0363":
            // 读取运动结束定位间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readMotionModeReportIntervalOnEnd
        case "0364":
            // 读取运动结束定位次数
            let number = dec(content)
            resultDic = [
                "number": number,
            ]
            operationID = .readMotionModeNumberOfFixOnEnd
        case "0365":
            // 读取运动结束判断时间
            let time = dec(content)
            resultDic = [
                "time": time,
            ]
            operationID = .readMotionModeTripEndTimeout
        case "0370":
            // 读取运动模式-静止定位开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readMotionModeEventsFixOnStationaryState
        case "0371":
            // 读取运动静止状态定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readPosStrategyOnStationary
        case "0372":
            // 读取运动禁止状态上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readReportIntervalOnStationary
        case "0380":
            // 读取定时+定期模式-定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readTimeSegmentedModeStrategy
        case "0381":
            // 读取定时+定期模式-定时时间段
            let list = MKWBSwiftSDKDataAdopter.parseTimeSegmentedModeTimePeriodSetting(content)
            resultDic = [
                "timeList": list,
            ]
            operationID = .readTimeSegmentedModeTimePeriodSetting
        case "0401":
            // 读取RSSI过滤规则
            resultDic = [
                "rssi": signed(content),
            ]
            operationID = .readRssiFilterValue
        case "0402":
            // 读取广播内容过滤逻辑
            resultDic = [
                "relationship": dec(content),
            ]
            operationID = .readFilterRelationship
        case "0403":
            // 读取过滤设备类型开关
            let other = is01(sub(content, 0, 2))
            let iBeacon = is01(sub(content, 2, 2))
            let uid = is01(sub(content, 4, 2))
            let url = is01(sub(content, 6, 2))
            let tlm = is01(sub(content, 8, 2))
            let bxp_acc = is01(sub(content, 10, 2))
            let bxp_th = is01(sub(content, 12, 2))
            let bxp_ts = is01(sub(content, 14, 2))
            let bxp_deviceInfo = is01(sub(content, 16, 2))
            let bxp_button = is01(sub(content, 18, 2))
            let bxp_pir = is01(sub(content, 20, 2))
            let bxp_tof = is01(sub(content, 22, 2))
            let bxp_beacon = is01(sub(content, 24, 2))
            let nano_beacon = is01(sub(content, 26, 2))
            resultDic = [
                "other": other,
                "iBeacon": iBeacon,
                "uid": uid,
                "url": url,
                "tlm": tlm,
                "bxp_acc": bxp_acc,
                "bxp_th": bxp_th,
                "bxp_ts": bxp_ts,
                "bxp_deviceInfo": bxp_deviceInfo,
                "bxp_button": bxp_button,
                "bxp_pir": bxp_pir,
                "bxp_tof": bxp_tof,
                "bxp_beacon": bxp_beacon,
                "nano_beacon": nano_beacon,
            ]
            operationID = .readFilterTypeStatus
        case "0410":
            // 读取精准过滤MAC开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByMacPreciseMatch
        case "0411":
            // 读取反向过滤MAC开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByMacReverseFilter
        case "0412":
            // 读取MAC过滤列表
            let macList = MKWBSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "macList": macList,
            ]
            operationID = .readFilterMACAddressList
        case "0418":
            // 读取精准过滤Adv Name开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByAdvNamePreciseMatch
        case "0419":
            // 读取反向过滤Adv Name开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByAdvNameReverseFilter
        case "0420":
            // 读取iBeacon类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByBeaconStatus
        case "0421":
            // 读取iBeacon类型过滤的Major范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByBeaconMajorRange
        case "0422":
            // 读取iBeacon类型过滤的Minor范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByBeaconMinorRange
        case "0423":
            // 读取iBeacon类型过滤的UUID
            resultDic = [
                "uuid": content,
            ]
            operationID = .readFilterByBeaconUUID
        case "0428":
            // 读取UID类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByUIDStatus
        case "0429":
            // 读取UID类型过滤的Namespace ID
            resultDic = [
                "namespaceID": content,
            ]
            operationID = .readFilterByUIDNamespaceID
        case "042a":
            // 读取UID类型过滤的Instance ID
            resultDic = [
                "instanceID": content,
            ]
            operationID = .readFilterByUIDInstanceID
        case "0430":
            // 读取URL类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByURLStatus
        case "0431":
            // 读取URL类型过滤内容
            var url = ""
            if content.count > 0 {
                let urlData = data.count >= 5 ? data.subdata(in: 5..<data.count) : Data()
                url = String(data: urlData, encoding: .utf8) ?? ""
            }
            resultDic = [
                "url": url,
            ]
            operationID = .readFilterByURLContent
        case "0438":
            // 读取TLM类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByTLMStatus
        case "0439":
            // 读取TLM过滤数据类型
            let version = dec(content)
            resultDic = [
                "version": version,
            ]
            operationID = .readFilterByTLMVersion
        case "0440":
            // 读取BXP-iBeacon类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByBXPBeaconStatus
        case "0441":
            // 读取BXP-iBeacon类型过滤的Major范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByBXPBeaconMajorRange
        case "0442":
            // 读取BXP-iBeacon类型过滤的Minor范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByBXPBeaconMinorRange
        case "0443":
            // 读取BXP-iBeacon类型过滤的UUID
            resultDic = [
                "uuid": content,
            ]
            operationID = .readFilterByBXPBeaconUUID
        case "0450":
            // 读取BeaconX Pro-ACC设备过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBXPAccFilterStatus
        case "0458":
            // 读取BeaconX Pro-T&H设备过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBXPTHFilterStatus
        case "0460":
            // 读取BXP-DeviceInfo类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBXPDeviceInfoFilterStatus
        case "0468":
            // 读取BXP-Button过滤条件开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBXPButtonFilterStatus
        case "0469":
            // 读取BXP-Button报警过滤开关
            let singlePresse = is01(sub(content, 0, 2))
            let doublePresse = is01(sub(content, 2, 2))
            let longPresse = is01(sub(content, 4, 2))
            let abnormal = is01(sub(content, 6, 2))
            resultDic = [
                "singlePresse": singlePresse,
                "doublePresse": doublePresse,
                "longPresse": longPresse,
                "abnormal": abnormal,
            ]
            operationID = .readBXPButtonAlarmFilterStatus
        case "0470":
            // 读取BXP-T&S TagID类型开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByBXPTagIDStatus
        case "0471":
            // 读取BXP-T&S TagID类型精准过滤tagID开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readPreciseMatchTagIDStatus
        case "0472":
            // 读取读取BXP-T&S TagID类型反向过滤tagID开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readReverseFilterTagIDStatus
        case "0473":
            // 读取BXP-T&S TagID过滤规则
            let tagIDList = MKWBSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "tagIDList": tagIDList,
            ]
            operationID = .readFilterBXPTagIDList
        case "0478":
            // 读取BXP-TOF设备过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterBXPTofStatus
        case "0479":
            // 读取BXP-TOF设备过滤MFG code
            let codeList = MKWBSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "codeList": codeList,
            ]
            operationID = .readFilterBXPTofMfgCodeList
        case "0480":
            // 读取PIR过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByPirStatus
        case "0481":
            // 读取PIR设备过滤sensor_detection_status
            let status = dec(content)
            resultDic = [
                "status": status,
            ]
            operationID = .readFilterByPirDetectionStatus
        case "0482":
            // 读取PIR设备过滤sensor_sensitivity
            let sensitivity = dec(content)
            resultDic = [
                "sensitivity": sensitivity,
            ]
            operationID = .readFilterByPirSensorSensitivity
        case "0483":
            // 读取PIR设备过滤door_status
            let status = dec(content)
            resultDic = [
                "status": status,
            ]
            operationID = .readFilterByPirDoorStatus
        case "0484":
            // 读取PIR设备过滤delay_response_status
            let status = dec(content)
            resultDic = [
                "status": status,
            ]
            operationID = .readFilterByPirDelayResponseStatus
        case "0485":
            // 读取PIR设备Major过滤范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByPirMajorRange
        case "0486":
            // 读取PIR设备Minor过滤范围
            let minValue = dec(content, 0, 4)
            let maxValue = dec(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            operationID = .readFilterByPirMinorRange
        case "0490":
            // 读取NanoBeaconInfo类型过滤开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByNanoBeaconStatus
        case "0491":
            // 读取NanoBeaconInfo类型过滤ADV TYPE
            let type = dec(content)
            resultDic = [
                "type": type,
            ]
            operationID = .readFilterByNanoBeaconAdvType
        case "0492":
            // 读取NanoBeaconInfo类型过滤Trigger Status
            let status = dec(content)
            resultDic = [
                "status": status,
            ]
            operationID = .readFilterByNanoBeaconTriggerStatus
        case "04f8":
            // 读取Other过滤条件开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readFilterByOtherStatus
        case "04f9":
            // 读取Other过滤条件的逻辑关系
            let relationship = MKWBSwiftSDKDataAdopter.parseOtherRelationship(content)
            resultDic = [
                "relationship": relationship,
            ]
            operationID = .readFilterByOtherRelationship
        case "04fa":
            // 读取Other的过滤条件列表
            let conditionList = MKWBSwiftSDKDataAdopter.parseOtherFilterConditionList(content)
            resultDic = [
                "conditionList": conditionList,
            ]
            operationID = .readFilterByOtherConditions
        case "0500":
            // 读取LoRaWAN网络状态
            resultDic = [
                "status": dec(content),
            ]
            operationID = .readLorawanNetworkStatus
        case "0501":
            // 读取LoRaWAN频段
            resultDic = [
                "region": dec(content),
            ]
            operationID = .readLorawanRegion
        case "0502":
            // 读取LoRaWAN入网类型
            resultDic = [
                "modem": dec(content),
            ]
            operationID = .readLorawanModem
        case "0503":
            // 读取LoRaWAN DEVEUI
            resultDic = [
                "devEUI": content,
            ]
            operationID = .readLorawanDEVEUI
        case "0504":
            // 读取LoRaWAN APPEUI
            resultDic = [
                "appEUI": content,
            ]
            operationID = .readLorawanAPPEUI
        case "0505":
            // 读取LoRaWAN APPKEY
            resultDic = [
                "appKey": content,
            ]
            operationID = .readLorawanAPPKEY
        case "0506":
            // 读取LoRaWAN DEVADDR
            resultDic = [
                "devAddr": content,
            ]
            operationID = .readLorawanDEVADDR
        case "0507":
            // 读取LoRaWAN APPSKEY
            resultDic = [
                "appSkey": content,
            ]
            operationID = .readLorawanAPPSKEY
        case "0508":
            // 读取LoRaWAN nwkSkey
            resultDic = [
                "nwkSkey": content,
            ]
            operationID = .readLorawanNWKSKEY
        case "050a":
            // 读取ADR_ACK_LIMIT
            resultDic = [
                "value": dec(content),
            ]
            operationID = .readLorawanADRACKLimit
        case "050b":
            // 读取ADR_ACK_DELAY
            resultDic = [
                "value": dec(content),
            ]
            operationID = .readLorawanADRACKDelay
        case "0520":
            // 读取LoRaWAN CH
            resultDic = [
                "CHL": dec(content, 0, 2),
                "CHH": dec(content, 2, 2),
            ]
            operationID = .readLorawanCH
        case "0521":
            // 读取LoRaWAN DR
            resultDic = [
                "DR": dec(content),
            ]
            operationID = .readLorawanDR
        case "0522":
            // 读取LoRaWAN 数据发送策略
            let isOn = is01(sub(content, 0, 2))
            let transmissions = dec(content, 2, 2)
            let DRL = dec(content, 4, 2)
            let DRH = dec(content, 6, 2)
            resultDic = [
                "isOn": isOn,
                "transmissions": transmissions,
                "DRL": DRL,
                "DRH": DRH,
            ]
            operationID = .readLorawanUplinkStrategy
        case "0523":
            // 读取LoRaWAN duty cycle
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readLorawanDutyCycleStatus
        case "0540":
            // 读取LoRaWAN devtime指令同步间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readLorawanDevTimeSyncInterval
        case "0541":
            // 读取LoRaWAN LinkCheckReq指令间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readLorawanNetworkCheckInterval
        case "0550":
            // 读取设备信息包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readDeviceInfoPayloadData
        case "0551":
            // 读取心跳数据包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readHeartbeatPayloadData
        case "0552":
            // 读取低电包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readLowPowerPayloadData
        case "0554":
            // 读取事件信息包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readEventPayloadData
        case "0555":
            // 读取定位包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readPositioningPayloadData
        case "055b":
            // 读取GPS极限定位包上行配置
            resultDic = [
                "type": dec(content, 0, 2),
                "retransmissionTimes": dec(content, 2, 2),
            ]
            operationID = .readGPSLimitPayloadData
        case "0600":
            // 读取下行请求定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readDownlinkPositioningStrategy
        case "0670":
            // 读取闲置功能使能
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readManDownDetection
        case "0671":
            // 读取Man Down检测超时时间
            resultDic = [
                "timeout": dec(content),
            ]
            operationID = .readManDownDetectionTimeout
        case "0672":
            // 读取Man Down定位策略
            let strategy = dec(content)
            resultDic = [
                "strategy": strategy,
            ]
            operationID = .readManDownDetectionStrategy
        case "0673":
            // 读取Man Down的定位数据上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readManDownDetectionReportInterval
        case "0674":
            // 读取ManDown开始事件开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readNotifyEventOnManDownStart
        case "0675":
            // 读取ManDown结束事件开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readNotifyEventOnManDownEnd
        case "0680":
            // 读取Alarm1触发方式
            resultDic = [
                "mode": dec(content),
            ]
            operationID = .readAlarm1TriggerMode
        case "0681":
            // 读取Alarm1退出需要长按时间
            resultDic = [
                "time": dec(content),
            ]
            operationID = .readAlarm1ExitTime
        case "0682":
            // 读取Alarm1定位策略
            resultDic = [
                "strategy": dec(content),
            ]
            operationID = .readAlarm1PositioningStrategy
        case "0683":
            // 读取Alarm1定位上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm1ReportInterval
        case "0684":
            // 读取Alarm1开始事件通知
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readAlarm1EventStart
        case "0685":
            // 读取Alarm1结束事件通知
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readAlarm1EventEnd
        case "0686":
            // 读取Alarm1自动退出方式
            resultDic = [
                "logic": dec(content),
            ]
            operationID = .readAlarm1ReportingDataLogic
        case "0687":
            // 读取事件类型1按次数退出状态下定位次数
            resultDic = [
                "count": dec(content),
            ]
            operationID = .readAlarm1ExitByReportMaxCount
        case "0688":
            // 读取事件类型1按次数退出状态下上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm1ExitByReportInterval
        case "0689":
            // 读取事件类型1按超时时间退出状态下时长
            resultDic = [
                "duration": dec(content),
            ]
            operationID = .readAlarm1ExitByAlarmMaxDuration
        case "068a":
            // 读取事件类型1按超时时间退出状态下上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm1ExitByAlarmReportInterval
        case "0690":
            // 读取Alarm2触发方式
            resultDic = [
                "mode": dec(content),
            ]
            operationID = .readAlarm2TriggerMode
        case "0691":
            // 读取Alarm2退出需要长按时间
            resultDic = [
                "time": dec(content),
            ]
            operationID = .readAlarm2ExitTime
        case "0692":
            // 读取Alarm2定位策略
            resultDic = [
                "strategy": dec(content),
            ]
            operationID = .readAlarm2PositioningStrategy
        case "0693":
            // 读取Alarm2定位上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm2ReportInterval
        case "0694":
            // 读取Alarm2开始事件通知
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readAlarm2EventStart
        case "0695":
            // 读取Alarm2结束事件通知
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readAlarm2EventEnd
        case "0696":
            // 读取Alarm2自动退出方式
            resultDic = [
                "logic": dec(content),
            ]
            operationID = .readAlarm2ReportingDataLogic
        case "0697":
            // 读取事件类型2按次数退出状态下定位次数
            resultDic = [
                "count": dec(content),
            ]
            operationID = .readAlarm2ExitByReportMaxCount
        case "0698":
            // 读取事件类型2按次数退出状态下上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm2ExitByReportInterval
        case "0699":
            // 读取事件类型2按超时时间退出状态下时长
            resultDic = [
                "duration": dec(content),
            ]
            operationID = .readAlarm2ExitByAlarmMaxDuration
        case "069a":
            // 读取事件类型2按超时时间退出状态下上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readAlarm2ExitByAlarmReportInterval
        case "0801":
            // 读取GPS极限上传开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readGpsLimitUploadStatus
        case "0808":
            // 读取室外蓝牙定位上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readOutdoorBLEReportInterval
        case "0809":
            // 读取室外GPS定位上报间隔
            resultDic = [
                "interval": dec(content),
            ]
            operationID = .readOutdoorGPSReportInterval
        case "0820":
            // 读取蓝牙定位机制
            resultDic = [
                "priority": dec(content),
            ]
            operationID = .readBluetoothFixMechanism
        case "0821":
            // 读取蓝牙定位超时时间
            resultDic = [
                "timeout": dec(content),
            ]
            operationID = .readBlePositioningTimeout
        case "0822":
            // 读取蓝牙定位MAC数量
            resultDic = [
                "number": dec(content),
            ]
            operationID = .readBlePositioningNumberOfMac
        case "0823":
            // 读取蓝牙beacon电压上报开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBeaconVoltageReportInBleFix
        case "0824":
            // 读取在BLE+GPS策略下上报BLE定位失败数据开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readBleFailureDateReport
        case "0830":
            // 读取GPS定位超时时间
            resultDic = [
                "timeout": dec(content),
            ]
            operationID = .readGPSFixPositioningTimeout
        case "0831":
            // 读取GPS定位PDOP
            resultDic = [
                "pdop": dec(content),
            ]
            operationID = .readGPSFixPDOP
        case "0832":
            // 读取L76K_GPS首次定位额外超时时间
            resultDic = [
                "duration": dec(content),
            ]
            operationID = .readGPSFixExtraPositioningDuration
        case "0833":
            // 读取L76K_GPS定位成功时上报卫星信号强度开关
            let isOn = is01(content)
            resultDic = [
                "isOn": isOn,
            ]
            operationID = .readGPSGNSSStatelliteDataReportStatus
        default:
            break
        }
        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKWBSwiftTaskOperationID = .default
        let success = (content == "01")
        switch cmd {
        case "0000":
            // 关机
            operationID = .powerOff
        case "0001":
            // 配置LoRaWAN 入网
            operationID = .restartDevice
        case "0002":
            // 恢复出厂设置
            operationID = .factoryReset
        case "0017":
            // 马达异常状态清除
            operationID = .motorStateReset
        case "0020":
            // 配置时间戳
            operationID = .configDeviceTime
        case "0021":
            // 配置时区
            operationID = .configTimeZone
        case "0022":
            // 配置设备心跳间隔
            operationID = .configHeartbeatInterval
        case "0023":
            // 配置指示灯开关状态
            operationID = .configIndicatorSettings
        case "0025":
            // 配置霍尔关机功能
            operationID = .configHallPowerOffStatus
        case "0026":
            // 配置关机信息上报状态
            operationID = .configShutdownPayloadStatus
        case "0028":
            // 配置三轴唤醒条件
            operationID = .configThreeAxisWakeupConditions
        case "0029":
            // 配置运动检测判断
            operationID = .configThreeAxisMotionParameters
        case "002a":
            // 配置马达震动强度
            operationID = .configVibrationIntensityType
        case "0100":
            // 清除电池电量数据
            operationID = .batteryReset
        case "0104":
            // 配置低电百分比
            operationID = .configLowPowerPrompt
        case "0106":
            // 配置低电触发心跳开关状态
            operationID = .configLowPowerPayloadStatus
        case "0107":
            // 配置低电状态下低电信息包上报间隔
            operationID = .configLowPowerPayloadInterval
        case "0108":
            // 配置充电自动开机功能
            operationID = .configAutoPowerOnAfterCharging
        case "0200":
            // 配置是否需要连接密码
            operationID = .configNeedPassword
        case "0201":
            // 配置连接密码
            operationID = .configPassword
        case "0202":
            // 配置蓝牙广播超时时间
            operationID = .configBroadcastTimeout
        case "0203":
            // 配置Beacon模式开关
            operationID = .configBeaconStatus
        case "0204":
            // 配置广播间隔
            operationID = .configAdvInterval
        case "0205":
            // 配置蓝牙TX Power
            operationID = .configTxPower
        case "0206":
            // 配置蓝牙广播名称
            operationID = .configDeviceName
        case "0300":
            // 配置工作模式
            operationID = .configWorkMode
        case "0310":
            // 配置待机模式定位策略
            operationID = .configStandbyModePositioningStrategy
        case "0320":
            // 设置定期模式定位策略
            operationID = .configPeriodicModePositioningStrategy
        case "0321":
            // 设置定期模式上报间隔
            operationID = .configPeriodicModeReportInterval
        case "0330":
            // 设置定时模式定位策略
            operationID = .configTimingModePositioningStrategy
        case "0331":
            // 设置定时模式时间点
            operationID = .configTimingModeReportingTimePoint
        case "0340":
            // 配置运动模式-运动开始事件信息开关
            operationID = .configMotionModeEventsNotifyEventOnStart
        case "0341":
            // 配置运动模式-运动开始定位开关
            operationID = .configMotionModeEventsFixOnStart
        case "0342":
            // 设置运动开始定位策略
            operationID = .configMotionModePosStrategyOnStart
        case "0343":
            // 设置运动开始定位上报次数
            operationID = .configMotionModeNumberOfFixOnStart
        case "0350":
            // 配置运动模式-运动中事件信息开关
            operationID = .configMotionModeEventsNotifyEventInTrip
        case "0351":
            // 配置运动模式-运动中定位开关
            operationID = .configMotionModeEventsFixInTrip
        case "0352":
            // 设置运动中定位策略
            operationID = .configMotionModePosStrategyInTrip
        case "0353":
            // 设置运动中定位间隔
            operationID = .configMotionModeReportIntervalInTrip
        case "0360":
            // 配置运动模式-运动结束事件信息开关
            operationID = .configMotionModeEventsNotifyEventOnEnd
        case "0361":
            // 配置运动模式-运动结束定位开关
            operationID = .configMotionModeEventsFixOnEnd
        case "0362":
            // 设置运动结束定位策略
            operationID = .configMotionModePosStrategyOnEnd
        case "0363":
            // 设置运动结束定位间隔
            operationID = .configMotionModeReportIntervalOnEnd
        case "0364":
            // 设置运动结束定位次数
            operationID = .configMotionModeNumberOfFixOnEnd
        case "0365":
            // 设置运动结束判断时间
            operationID = .configMotionModeTripEndTimeout
        case "0370":
            // 配置运动模式-静止定位开关
            operationID = .configMotionModeEventsFixOnStationaryState
        case "0371":
            // 配置运动静止状态定位策略
            operationID = .configPosStrategyOnStationary
        case "0372":
            // 配置运动禁止状态上报间隔
            operationID = .configReportIntervalOnStationary
        case "0380":
            // 配置定时+定期模式-定位策略
            operationID = .configTimeSegmentedModeStrategy
        case "0381":
            // 定时+定期模式-定时时间段
            operationID = .configTimeSegmentedModeTimePeriodSetting
        case "0401":
            // 配置rssi过滤规则
            operationID = .configRssiFilterValue
        case "0402":
            // 配置广播内容过滤逻辑
            operationID = .configFilterRelationship
        case "0410":
            // 配置精准过滤MAC开关
            operationID = .configFilterByMacPreciseMatch
        case "0411":
            // 配置反向过滤MAC开关
            operationID = .configFilterByMacReverseFilter
        case "0412":
            // 配置MAC过滤规则
            operationID = .configFilterMACAddressList
        case "0418":
            // 配置精准过滤Adv Name开关
            operationID = .configFilterByAdvNamePreciseMatch
        case "0419":
            // 配置反向过滤Adv Name开关
            operationID = .configFilterByAdvNameReverseFilter
        case "0420":
            // 配置iBeacon类型过滤开关
            operationID = .configFilterByBeaconStatus
        case "0421":
            // 配置iBeacon类型过滤Major范围
            operationID = .configFilterByBeaconMajor
        case "0422":
            // 配置iBeacon类型过滤Minor范围
            operationID = .configFilterByBeaconMinor
        case "0423":
            // 配置iBeacon类型过滤UUID
            operationID = .configFilterByBeaconUUID
        case "0428":
            // 配置UID类型过滤开关
            operationID = .configFilterByUIDStatus
        case "0429":
            // 配置UID类型过滤Namespace ID.
            operationID = .configFilterByUIDNamespaceID
        case "042a":
            // 配置UID类型过滤Instace ID.
            operationID = .configFilterByUIDInstanceID
        case "0430":
            // 配置URL类型过滤开关
            operationID = .configFilterByURLStatus
        case "0431":
            // 配置URL类型过滤的内容
            operationID = .configFilterByURLContent
        case "0438":
            // 配置TLM类型开关
            operationID = .configFilterByTLMStatus
        case "0439":
            // 配置TLM过滤数据类型
            operationID = .configFilterByTLMVersion
        case "0440":
            // 配置BXP-iBeacon类型过滤开关
            operationID = .configFilterByBXPBeaconStatus
        case "0441":
            // 配置BXP-iBeacon类型过滤Major范围
            operationID = .configFilterByBXPBeaconMajor
        case "0442":
            // 配置BXP-iBeacon类型过滤Minor范围
            operationID = .configFilterByBXPBeaconMinor
        case "0443":
            // 配置BXP-iBeacon类型过滤UUID
            operationID = .configFilterByBXPBeaconUUID
        case "0450":
            // 配置BeaconX Pro-ACC设备过滤开关
            operationID = .configBXPAccFilterStatus
        case "0458":
            // 配置BeaconX Pro-TH设备过滤开关
            operationID = .configBXPTHFilterStatus
        case "0460":
            // 配置BXP-DeviceInfo过滤开关
            operationID = .configFilterByBXPDeviceInfoStatus
        case "0468":
            // 配置BXP-Button过滤开关
            operationID = .configFilterByBXPButtonStatus
        case "0469":
            // 配置BXP-Button类型过滤内容
            operationID = .configFilterByBXPButtonAlarmStatus
        case "0470":
            // 配置BXP-T&S TagID类型过滤开关
            operationID = .configFilterByBXPTagIDStatus
        case "0471":
            // 配置BXP-T&S TagID类型精准过滤Tag-ID开关
            operationID = .configPreciseMatchTagIDStatus
        case "0472":
            // 配置BXP-T&S TagID类型反向过滤Tag-ID开关
            operationID = .configReverseFilterTagIDStatus
        case "0473":
            // 配置BXP-T&S TagID过滤规则
            operationID = .configFilterBXPTagIDList
        case "0478":
            // 配置BXP-TOF设备过滤开关
            operationID = .configFilterByTofStatus
        case "0479":
            // 配置BXP-TOF设备过滤开关
            operationID = .configFilterBXPTofList
        case "0480":
            // 配置PIR设备过滤开关
            operationID = .configFilterByPirStatus
        case "0481":
            // 配置PIR设备过滤sensor_detection_status
            operationID = .configFilterByPirDetectionStatus
        case "0482":
            // 配置PIR设备过滤sensor_sensitivity
            operationID = .configFilterByPirSensorSensitivity
        case "0483":
            // 配置PIR设备过滤door_status
            operationID = .configFilterByPirDoorStatus
        case "0484":
            // 配置PIR设备过滤delay_response_status
            operationID = .configFilterByPirDelayResponseStatus
        case "0485":
            // 配置PIR设备Major过滤范围
            operationID = .configFilterByPirMajor
        case "0486":
            // 配置PIR设备Minor过滤范围
            operationID = .configFilterByPirMinor
        case "0490":
            // 配置NanoBeaconInfo类型过滤开关
            operationID = .configFilterByNanoBeaconStatus
        case "0491":
            // 配置NanoBeaconInfo类型过滤ADV TYPE
            operationID = .configFilterByNanoBeaconAdvType
        case "0492":
            // 配置NanoBeaconInfo类型过滤Trigger Status
            operationID = .configFilterByNanoBeaconTriggerStatus
        case "04f8":
            // 配置Other过滤关系开关
            operationID = .configFilterByOtherStatus
        case "04f9":
            // 配置Other过滤条件逻辑关系
            operationID = .configFilterByOtherRelationship
        case "04fa":
            // 配置Other过滤条件列表
            operationID = .configFilterByOtherConditions
        case "0501":
            // 配置LoRaWAN频段
            operationID = .configRegion
        case "0502":
            // 配置LoRaWAN入网类型
            operationID = .configModem
        case "0503":
            // 配置LoRaWAN DEVEUI
            operationID = .configDEVEUI
        case "0504":
            // 配置LoRaWAN APPEUI
            operationID = .configAPPEUI
        case "0505":
            // 配置LoRaWAN APPKEY
            operationID = .configAPPKEY
        case "0506":
            // 配置LoRaWAN DEVADDR
            operationID = .configDEVADDR
        case "0507":
            // 配置LoRaWAN APPSKEY
            operationID = .configAPPSKEY
        case "0508":
            // 配置LoRaWAN nwkSkey
            operationID = .configNWKSKEY
        case "050a":
            // 配置ADR_ACK_LIMIT
            operationID = .configLorawanADRACKLimit
        case "050b":
            // 配置ADR_ACK_DELAY
            operationID = .configLorawanADRACKDelay
        case "0520":
            // 配置LoRaWAN CH
            operationID = .configCHValue
        case "0521":
            // 配置LoRaWAN DR
            operationID = .configDRValue
        case "0522":
            // 配置LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "0523":
            // 配置LoRaWAN duty cycle
            operationID = .configDutyCycleStatus
        case "0540":
            // 配置LoRaWAN devtime指令同步间隔
            operationID = .configTimeSyncInterval
        case "0541":
            // 配置LoRaWAN LinkCheckReq指令间隔
            operationID = .configNetworkCheckInterval
        case "0550":
            // 配置设备信息包上行配置
            operationID = .configDeviceInfoPayload
        case "0551":
            // 配置心跳包上行配置
            operationID = .configHeartbeatPayload
        case "0552":
            // 配置低电包上行配置
            operationID = .configLowPowerPayload
        case "0554":
            // 配置事件信息包上行配置
            operationID = .configEventPayloadWithMessageType
        case "0555":
            // 配置定位包上行配置
            operationID = .configPositioningPayload
        case "055b":
            // 配置GPS极限定位包上行配置
            operationID = .configGPSLimitPayload
        case "0600":
            // 配置下行请求定位策略
            operationID = .configDownlinkPositioningStrategyy
        case "0670":
            // 配置闲置功能使能
            operationID = .configManDownDetectionStatus
        case "0671":
            // 配置Man Down检测超时时间
            operationID = .configManDownDetectionTimeout
        case "0672":
            // 配置Man Down定位策略
            operationID = .configManDownPositioningStrategyy
        case "0673":
            // Man Down的定位数据上报间隔
            operationID = .configManDownDetectionReportInterval
        case "0674":
            // 配置ManDown开始事件开关
            operationID = .configNotifyEventOnManDownStart
        case "0675":
            // 配置ManDown结束事件开关
            operationID = .configNotifyEventOnManDownEnd
        case "0680":
            // 配置Alarm1触发方式
            operationID = .configAlarm1TriggerMode
        case "0681":
            // 配置Alarm1退出长按时间
            operationID = .configAlarm1ExitTime
        case "0682":
            // 配置Alarm1定位策略
            operationID = .configAlarm1PositioningStrategy
        case "0683":
            // 配置Alarm1定位上报间隔
            operationID = .configAlarm1ReportInterval
        case "0684":
            // 配置Alarm1开始事件通知
            operationID = .configAlarm1EventStart
        case "0685":
            // 配置Alarm1结束事件通知
            operationID = .configAlarm1EventEnd
        case "0686":
            // 配置Alarm1自动退出方式
            operationID = .configAlarm1ReportingDataLogic
        case "0687":
            // 配置事件类型1按次数退出状态下定位次数
            operationID = .configAlarm1ExitByReportMaxCount
        case "0688":
            // 配置事件类型1按次数退出状态下上报间隔
            operationID = .configAlarm1ExitByReportInterval
        case "0689":
            // 配置事件类型1按超时时间退出状态下时长
            operationID = .configAlarm1ExitByAlarmMaxDuration
        case "068a":
            // 配置事件类型1按超时时间退出状态下上报间隔
            operationID = .configAlarm1ExitByAlarmReportInterval
        case "0690":
            // 配置Alarm2触发方式
            operationID = .configAlarm2TriggerMode
        case "0691":
            // 配置Alarm2退出长按时间
            operationID = .configAlarm2ExitTime
        case "0692":
            // 配置Alarm2定位策略
            operationID = .configAlarm2PositioningStrategy
        case "0693":
            // 配置Alarm2定位上报间隔
            operationID = .configAlarm2ReportInterval
        case "0694":
            // 配置Alarm2开始事件通知
            operationID = .configAlarm2EventStart
        case "0695":
            // 配置Alarm2结束事件通知
            operationID = .configAlarm2EventEnd
        case "0696":
            // 配置Alarm2自动退出方式
            operationID = .configAlarm2ReportingDataLogic
        case "0697":
            // 配置事件类型2按次数退出状态下定位次数
            operationID = .configAlarm2ExitByReportMaxCount
        case "0698":
            // 配置事件类型2按次数退出状态下上报间隔
            operationID = .configAlarm2ExitByReportInterval
        case "0699":
            // 配置事件类型2按超时时间退出状态下时长
            operationID = .configAlarm2ExitByAlarmMaxDuration
        case "069a":
            // 配置事件类型2按超时时间退出状态下上报间隔
            operationID = .configAlarm2ExitByAlarmReportInterval
        case "0801":
            // 配置GPS极限上传开关
            operationID = .configGpsLimitUploadStatus
        case "0808":
            // 配置室外蓝牙定位上报间隔
            operationID = .configOutdoorBLEReportInterval
        case "0809":
            // 配置室外GPS定位上报间隔
            operationID = .configOutdoorGPSReportInterval
        case "0820":
            // 配置蓝牙定位机制
            operationID = .configBluetoothFixMechanism
        case "0821":
            // 配置蓝牙定位超时时间
            operationID = .configBlePositioningTimeout
        case "0822":
            // 配置蓝牙定位mac数量
            operationID = .configBlePositioningNumberOfMac
        case "0823":
            // 配置蓝牙beacon电压上报开关
            operationID = .configBeaconVoltageReportInBleFixStatus
        case "0824":
            // 配置在BLE+GPS策略下上报BLE定位失败数据开关
            operationID = .configBleFailureDateReport
        case "0830":
            // 配置GPS定位超时时间
            operationID = .configGPSFixPositioningTimeout
        case "0831":
            // 配置GPS定位PDOP
            operationID = .configGPSFixPDOP
        case "0832":
            // 配置L76K_GPS首次定位额外超时时间
            operationID = .configGPSFixExtraPositioningDuration
        case "0833":
            // 配置L76K_GPS定位成功时上报卫星信号强度开关
            operationID = .configGPSGNSSStatelliteDataReportStatus
        default:
            break
        }
        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    // MARK: - Private method

    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                operationID: MKWBSwiftTaskOperationID) -> [String: Any] {
        ["returnData": returnData, "operationID": operationID.rawValue]
    }

    // MARK: - 解析辅助

    /// 十六进制字符串转十进制字符串
    private static func dec(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))
    }

    /// 按位置截取十六进制字符串后转十进制字符串
    private static func dec(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: location, length: length))
    }

    /// 有符号十六进制字符串转十进制字符串
    private static func signed(_ content: String) -> String {
        String(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))
    }

    /// 状态位是否为 01
    private static func is01(_ value: String) -> Bool {
        value == "01"
    }

    /// 截取十六进制字符串
    private static func sub(_ content: String, _ location: Int, _ length: Int) -> String {
        content.bleSubstring(from: location, length: length)
    }
}
