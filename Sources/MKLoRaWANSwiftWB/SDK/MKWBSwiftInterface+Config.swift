//
//  MKWBSwiftInterface+Config.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let maxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKWBInterface (MKWBConfig)`）

public extension MKWBSwiftInterface {

    // MARK: - 设备控制

    /// 关机
    static func wb_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed01000000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 设备重新入网
    static func wb_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed01000100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 恢复出厂设置
    static func wb_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed01000200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 马达异常状态清除
    static func wb_motorStateReset(sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .motorStateReset,
                   data: "ed01001700",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置时间戳
    static func wb_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        configData(withTaskID: .configDeviceTime,
                   data: "ed01002004" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置时区
    /// - Parameter timeZone: -24~28（时区以 30 分钟为单位，UTC-12:00~UTC+14:00）
    static func wb_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        configData(withTaskID: .configTimeZone,
                   data: "ed01002101" + zoneString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置设备心跳间隔
    /// - Parameter interval: 300s~86400s
    static func wb_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 300 || interval > 86400 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        configData(withTaskID: .configHeartbeatInterval,
                   data: "ed01002204" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置指示灯开关状态
    static func wb_configIndicatorSettings(_ params: MKWBSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKWBSwiftSDKDataAdopter.parseIndicatorSettingsCommand(params)
        if value.isEmpty {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value.count / 2), byteLen: 1)
        configData(withTaskID: .configIndicatorSettings,
                   data: "ed010023" + len + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置霍尔关机功能
    static func wb_configHallPowerOffStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100250101" : "ed0100250100")
        configData(withTaskID: .configHallPowerOffStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置关机信息上报状态
    static func wb_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100260101" : "ed0100260100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置三轴唤醒条件
    /// - Parameters:
    ///   - threshold: 1~20
    ///   - duration: 1~10
    static func wb_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: "ed01002802" + thresholdString + durationString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动检测判断
    /// - Parameters:
    ///   - threshold: 10~250
    ///   - duration: 1~50
    static func wb_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: "ed01002902" + thresholdString + durationString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置马达震动强度
    static func wb_configVibrationIntensityType(_ type: MKWBSwiftVibrationIntensityType,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        var value = "00"
        if type == .low {
            // 30
            value = "1e"
        } else if type == .medium {
            // 50
            value = "32"
        } else if type == .high {
            // 80
            value = "50"
        }
        configData(withTaskID: .configVibrationIntensityType,
                   data: "ed01002a01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 电池相关参数

    /// 清除电池电量数据
    static func wb_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed01010000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电百分比
    static func wb_configLowPowerPrompt(_ prompt: MKWBSwiftLowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt,
                   data: "ed01010401" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电触发心跳开关状态
    static func wb_configLowPowerPayloadStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101060101" : "ed0101060100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电状态下低电信息包上报间隔
    /// - Parameter interval: 1~255
    static func wb_configLowPowerPayloadInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configLowPowerPayloadInterval,
                   data: "ed01010701" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置充电自动开机功能
    static func wb_configAutoPowerOnAfterCharging(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101080101" : "ed0101080100")
        configData(withTaskID: .configAutoPowerOnAfterCharging,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// 配置是否需要连接密码
    static func wb_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed0102000101" : "ed0102000100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置连接密码
    /// - Parameter password: 8 位 ascii 码
    static func wb_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.count != 8 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password.utf16 {
            commandData += String(format: "%1lx", UInt(char))
        }
        configData(withTaskID: .configPassword,
                   data: "ed01020108" + commandData,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙广播超时时间
    /// - Parameter timeout: 1Min~60Mins
    static func wb_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBroadcastTimeout,
                   data: "ed01020201" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Beacon 模式开关
    static func wb_configBeaconStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0102030101" : "ed0102030100")
        configData(withTaskID: .configBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置广播间隔
    /// - Parameter interval: 1~100
    static func wb_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configAdvInterval,
                   data: "ed01020401" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙 TX Power
    static func wb_configTxPower(_ txPower: MKWBSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let value = MKWBSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: "ed01020501" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙广播名称
    /// - Parameter deviceName: 0~16 个 ascii 字符
    static func wb_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 16 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        configData(withTaskID: .configDeviceName,
                   data: "ed010206" + lenString + tempString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// 配置工作模式
    static func wb_configWorkMode(_ deviceMode: MKWBSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKWBSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        configData(withTaskID: .configWorkMode,
                   data: "ed01030001" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置待机模式定位策略
    static func wb_configStandbyModePositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configStandbyModePositioningStrategy,
                   data: "ed01031001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定期模式定位策略
    static func wb_configPeriodicModePositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: "ed01032001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定期模式上报间隔
    /// - Parameter interval: 30s~86400s
    static func wb_configPeriodicModeReportInterval(_ interval: Int64,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 30 || interval > 86400 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: "ed01032104" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时模式定位策略
    static func wb_configTimingModePositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: "ed01033001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时模式时间点
    static func wb_configTimingModeReportingTimePoint(_ dataList: [MKWBSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKWBSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if dataString.isEmpty {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: "ed010331" + dataString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动开始事件信息开关
    static func wb_configMotionModeEventsNotifyEventOnStart(_ isOn: Bool,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103400101" : "ed0103400100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动开始定位开关
    static func wb_configMotionModeEventsFixOnStart(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103410101" : "ed0103410100")
        configData(withTaskID: .configMotionModeEventsFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动开始定位策略
    static func wb_configMotionModePosStrategyOnStart(_ strategy: MKWBSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: "ed01034201" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动开始定位上报次数
    /// - Parameter number: 1~10
    static func wb_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: "ed01034301" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动中事件信息开关
    static func wb_configMotionModeEventsNotifyEventInTrip(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103500101" : "ed0103500100")
        configData(withTaskID: .configMotionModeEventsNotifyEventInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动中定位开关
    static func wb_configMotionModeEventsFixInTrip(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103510101" : "ed0103510100")
        configData(withTaskID: .configMotionModeEventsFixInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动中定位策略
    static func wb_configMotionModePosStrategyInTrip(_ strategy: MKWBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: "ed01035201" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动中定位间隔
    /// - Parameter interval: 10s~86400s
    static func wb_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: "ed01035304" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动结束事件信息开关
    static func wb_configMotionModeEventsNotifyEventOnEnd(_ isOn: Bool,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103600101" : "ed0103600100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-运动结束定位开关
    static func wb_configMotionModeEventsFixOnEnd(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103610101" : "ed0103610100")
        configData(withTaskID: .configMotionModeEventsFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位策略
    static func wb_configMotionModePosStrategyOnEnd(_ strategy: MKWBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: "ed01036201" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位间隔
    /// - Parameter interval: 10s~300s
    static func wb_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: "ed01036302" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束定位次数
    /// - Parameter number: 1~10
    static func wb_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: "ed01036401" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动结束判断时间
    /// - Parameter time: 1~180
    static func wb_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 180 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: "ed01036501" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动模式-静止定位开关
    static func wb_configMotionModeEventsFixOnStationaryState(_ isOn: Bool,
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103700101" : "ed0103700100")
        configData(withTaskID: .configMotionModeEventsFixOnStationaryState,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动静止状态定位策略
    static func wb_configPosStrategyOnStationary(_ strategy: MKWBSwiftPositioningStrategy,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configPosStrategyOnStationary,
                   data: "ed01037101" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置运动禁止状态上报间隔
    /// - Parameter interval: 1s~14400s
    static func wb_configReportIntervalOnStationary(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configReportIntervalOnStationary,
                   data: "ed01037202" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时+定期模式-定位策略
    static func wb_configTimeSegmentedModeStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configTimeSegmentedModeStrategy,
                   data: "ed01038001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定时+定期模式-定时时间段
    static func wb_configTimeSegmentedModeTimePeriodSetting(_ dataList: [MKWBSwiftTimeSegmentedModeTimePeriodSettingProtocol],
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let dataString = MKWBSwiftSDKDataAdopter.fetchimeSegmentedModeTimePeriodSetting(dataList)
        if dataString.isEmpty {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configTimeSegmentedModeTimePeriodSetting,
                   data: "ed010381" + dataString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙扫描过滤参数

    /// 配置 RSSI 过滤规则
    /// - Parameter rssi: -127~0
    static func wb_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        configData(withTaskID: .configRssiFilterValue,
                   data: "ed01040101" + rssiValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置广播内容过滤逻辑
    static func wb_configFilterRelationship(_ relationship: MKWBSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterRelationship,
                   data: "ed01040201" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置精准过滤 MAC 开关
    static func wb_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104100101" : "ed0104100100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置反向过滤 MAC 开关
    static func wb_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104110101" : "ed0104110100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 MAC 过滤规则
    /// - Parameter macList: 最多 10 个
    static func wb_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var macString = ""
        for mac in macList {
            if (mac.count % 2 != 0) || mac.isEmpty || mac.count > 12 || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
            macString += (tempLen + mac)
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterMACAddressList,
                   data: "ed010412" + dataLen + macString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置精准过滤 Adv Name 开关
    static func wb_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104180101" : "ed0104180100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置反向过滤 Adv Name 开关
    static func wb_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104190101" : "ed0104190100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Adv Name 过滤规则（多帧指令）
    /// - Parameter nameList: 最多 10 个，每个 1~20 个 ascii 字符
    static func wb_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if nameList.isEmpty {
            // 无列表
            configData(withTaskID: .configFilterAdvNameList,
                       data: "ee01041a010000",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            guard !name.isEmpty, name.count <= 20, MKSwiftBleSDKAdopter.asciiString(name) else {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
            var nameAscii = ""
            for char in name.utf16 {
                nameAscii += String(format: "%1lx", UInt(char))
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            if i == totalNum - 1 {
                // 最后一帧
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                commandList.append(String(nameString[start...]))
            } else {
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                let end = nameString.index(start, offsetBy: 2 * maxDataLen)
                commandList.append(String(nameString[start..<end]))
            }
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)

        let dataQueue = DispatchQueue(label: "filterNameListQueue")
        let timer = DispatchSource.makeTimerSource(queue: dataQueue)
        nonisolated(unsafe) var commandIndex = 0
        timer.schedule(deadline: .now(), repeating: .milliseconds(50))
        timer.setEventHandler {
            if commandIndex >= commandList.count {
                // 停止
                timer.cancel()
                let operation = MKWBSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
                }, completeBlock: { _, returnData in
                    let resultDic = returnData as? [String: Any]
                    let success = (resultDic?["success"] as? Bool) ?? false
                    if !success {
                        MKWBSwiftCentralManager.shared.operationFailed(MKWBSwiftError.operation("Set params error"),
                                                                       block: failedBlock)
                        return
                    }
                    MKWBSwiftCentralManager.shared.dispatchMainSafe {
                        sucBlock()
                    }
                })
                MKWBSwiftCentralManager.shared.addOperation(operation)
                return
            }
            let tempCommandString = commandList[commandIndex]
            let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
            let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
            let commandString = "ee01041a" + totalNumberHex + indexHex + totalLenHex + tempCommandString
            if let customCharacteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.wb_custom {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                         characteristic: customCharacteristic,
                                                                         type: .withResponse)
            }
            commandIndex += 1
        }
        timer.resume()
    }

    /// 配置 iBeacon 类型过滤开关
    static func wb_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104200101" : "ed0104200100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 Major 范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByBeaconMajorWithMinValue(_ minValue: Int,
                                                         maxValue: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: "ed01042104" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 Minor 范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByBeaconMinorWithMinValue(_ minValue: Int,
                                                         maxValue: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: "ed01042204" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 UUID
    /// - Parameter uuid: 最长 32 个十六进制字符
    static func wb_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if !uuid.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: "ed010423" + lenString + uuid,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤开关
    static func wb_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104280101" : "ed0104280100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤的 Namespace ID
    /// - Parameter namespaceID: 最长 20 个十六进制字符
    static func wb_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if namespaceID.count > 20 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if !namespaceID.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID) || namespaceID.count % 2 != 0 {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: "ed010429" + lenString + namespaceID,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤的 Instance ID
    /// - Parameter instanceID: 最长 12 个十六进制字符
    static func wb_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if instanceID.count > 12 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if !instanceID.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) || instanceID.count % 2 != 0 {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: "ed01042a" + lenString + instanceID,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 URL 类型过滤开关
    static func wb_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104300101" : "ed0104300100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 URL 类型过滤的内容
    /// - Parameter content: 最长 100 个 ascii 字符
    static func wb_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.count > 100 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if content.isEmpty {
            configData(withTaskID: .configFilterByURLContent,
                       data: "ed01043100",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var tempString = ""
        for char in content.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count), byteLen: 1)
        configData(withTaskID: .configFilterByURLContent,
                   data: "ed010431" + lenString + tempString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 TLM 类型过滤开关
    static func wb_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104380101" : "ed0104380100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 TLM 过滤数据类型
    static func wb_configFilterByTLMVersion(_ version: MKWBSwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        configData(withTaskID: .configFilterByTLMVersion,
                   data: "ed01043901" + versionString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤开关
    static func wb_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104400101" : "ed0104400100")
        configData(withTaskID: .configFilterByBXPBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 Major 范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByBXPBeaconMajorWithMinValue(_ minValue: Int,
                                                            maxValue: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBXPBeaconMajor,
                   data: "ed01044104" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 Minor 范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByBXPBeaconMinorWithMinValue(_ minValue: Int,
                                                            maxValue: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBXPBeaconMinor,
                   data: "ed01044204" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 UUID
    /// - Parameter uuid: 最长 32 个十六进制字符
    static func wb_configFilterByBXPBeaconUUID(_ uuid: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if uuid.count > 32 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        if !uuid.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count % 2 != 0 {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByBXPBeaconUUID,
                   data: "ed010443" + lenString + uuid,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BeaconX Pro-ACC 设备过滤开关
    static func wb_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104500101" : "ed0104500100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BeaconX Pro-TH 设备过滤开关
    static func wb_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104580101" : "ed0104580100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-DeviceInfo 过滤开关
    static func wb_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104600101" : "ed0104600100")
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-Button 过滤开关
    static func wb_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104680101" : "ed0104680100")
        configData(withTaskID: .configFilterByBXPButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-Button 类型过滤内容
    static func wb_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01046904"
            + (singlePress ? "01" : "00")
            + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00")
            + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-T&S TagID 类型过滤开关
    static func wb_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104700101" : "ed0104700100")
        configData(withTaskID: .configFilterByBXPTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-T&S TagID 类型精准过滤 Tag-ID 开关
    static func wb_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104710101" : "ed0104710100")
        configData(withTaskID: .configPreciseMatchTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-T&S TagID 类型反向过滤 Tag-ID 开关
    static func wb_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104720101" : "ed0104720100")
        configData(withTaskID: .configReverseFilterTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-T&S TagID 过滤规则
    /// - Parameter tagIDList: 最多 10 个
    static func wb_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if tagIDList.count > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var tagIDString = ""
        for tagID in tagIDList {
            if (tagID.count % 2 != 0) || tagID.isEmpty || tagID.count > 12 || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.count / 2), byteLen: 1)
            tagIDString += (tempLen + tagID)
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterBXPTagIDList,
                   data: "ed010473" + dataLen + tagIDString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-TOF 设备过滤开关
    static func wb_configFilterByTofStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104780101" : "ed0104780100")
        configData(withTaskID: .configFilterByTofStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 BXP-TOF 设备过滤 MFG code 列表
    /// - Parameter codeList: 最多 10 个
    static func wb_configFilterBXPTofList(_ codeList: [String],
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if codeList.count > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var codeString = ""
        for code in codeList {
            if (code.count % 2 != 0) || code.isEmpty || code.count > 4 || !MKSwiftBleSDKAdopter.checkHexCharacter(code) {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(code.count / 2), byteLen: 1)
            codeString += (tempLen + code)
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(codeString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterBXPTofList,
                   data: "ed010479" + dataLen + codeString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤开关
    static func wb_configFilterByPirStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104800101" : "ed0104800100")
        configData(withTaskID: .configFilterByPirStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 sensor_detection_status
    static func wb_configFilterByPirDetectionStatus(_ status: MKWBSwiftDetectionStatus,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDetectionStatus,
                   data: "ed01048101" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 sensor_sensitivity
    static func wb_configFilterByPirSensorSensitivity(_ sensitivity: MKWBSwiftSensorSensitivity,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sensitivity.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirSensorSensitivity,
                   data: "ed01048201" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 door_status
    static func wb_configFilterByPirDoorStatus(_ status: MKWBSwiftDoorStatus,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDoorStatus,
                   data: "ed01048301" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 delay_response_status
    static func wb_configFilterByPirDelayResponseStatus(_ status: MKWBSwiftDelayResponseStatus,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDelayResponseStatus,
                   data: "ed01048401" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备 Major 过滤范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByPirMajorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByPirMajor,
                   data: "ed01048504" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 PIR 设备 Minor 过滤范围
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    static func wb_configFilterByPirMinorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByPirMinor,
                   data: "ed01048604" + minString + maxString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 NanoBeaconInfo 类型过滤开关
    static func wb_configFilterByNanoBeaconStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104900101" : "ed0104900100")
        configData(withTaskID: .configFilterByNanoBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 NanoBeaconInfo 类型过滤 ADV TYPE
    static func wb_configFilterByNanoBeaconAdvType(_ type: MKWBSwiftNanoBeaconAdvType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByNanoBeaconAdvType,
                   data: "ed01049101" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 NanoBeaconInfo 类型过滤 Trigger Status
    static func wb_configFilterByNanoBeaconTriggerStatus(_ status: MKWBSwiftNanoBeaconTriggerStatus,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByNanoBeaconTriggerStatus,
                   data: "ed01049201" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Other 过滤关系开关
    static func wb_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104f80101" : "ed0104f80100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Other 过滤条件逻辑关系
    static func wb_configFilterByOtherRelationship(_ relationship: MKWBSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKWBSwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: "ed0104f901" + type,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Other 过滤条件列表
    /// - Parameter conditions: 最多 3 个
    static func wb_configFilterByOtherConditions(_ conditions: [MKWBSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for params in conditions {
            if !MKWBSwiftSDKDataAdopter.isConfirmRawFilterProtocol(params) {
                failedBlock(MKWBSwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(params.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(params.maxIndex), byteLen: 1)
            let content = params.dataType + start + end + params.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByOtherConditions,
                   data: "ed0104fa" + lenString + dataContent,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备 LoRaWAN 信息设置

    /// 配置 LoRaWAN 频段
    static func wb_configRegion(_ region: MKWBSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let value = MKWBSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: "ed01050101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 入网类型
    static func wb_configModem(_ modem: MKWBSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed0105020101" : "ed0105020102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN DEVEUI
    /// - Parameter devEUI: 16 个十六进制字符
    static func wb_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configDEVEUI,
                   data: "ed01050308" + devEUI,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN APPEUI
    /// - Parameter appEUI: 16 个十六进制字符
    static func wb_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPEUI,
                   data: "ed01050408" + appEUI,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN APPKEY
    /// - Parameter appKey: 32 个十六进制字符
    static func wb_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPKEY,
                   data: "ed01050510" + appKey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN DEVADDR
    /// - Parameter devAddr: 8 个十六进制字符
    static func wb_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configDEVADDR,
                   data: "ed01050604" + devAddr,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN APPSKEY
    /// - Parameter appSkey: 32 个十六进制字符
    static func wb_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configAPPSKEY,
                   data: "ed01050710" + appSkey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN NWKSKEY
    /// - Parameter nwkSkey: 32 个十六进制字符
    static func wb_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        configData(withTaskID: .configNWKSKEY,
                   data: "ed01050810" + nwkSkey,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 ADR_ACK_LIMIT
    /// - Parameter value: 1~255
    static func wb_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: "ed01050a01" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 ADR_ACK_DELAY
    /// - Parameter value: 1~255
    static func wb_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: "ed01050b01" + valueString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN CH
    /// - Parameters:
    ///   - chlValue: 0~95
    ///   - chhValue: chlValue~95
    static func wb_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        configData(withTaskID: .configCHValue,
                   data: "ed01052002" + lowValue + highValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN DR
    /// - Parameter drValue: 0~5
    static func wb_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        configData(withTaskID: .configDRValue,
                   data: "ed01052101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 数据发送策略
    /// - Parameters:
    ///   - isOn: ADR 是否开启
    ///   - transmissions: 1/2
    ///   - DRL: ADR 关闭时，范围 0~6
    ///   - DRH: ADR 关闭时，范围 DRL~6
    static func wb_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed01052204" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN duty cycle
    static func wb_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105230101" : "ed0105230100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 同步指令间隔
    /// - Parameter interval: 0h~255h
    static func wb_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configTimeSyncInterval,
                   data: "ed01054001" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN LinkCheckReq 间隔
    /// - Parameter interval: 0h~255h
    static func wb_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configNetworkCheckInterval,
                   data: "ed01054101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置设备信息包上行配置
    /// - Parameter times: 1~4
    static func wb_configDeviceInfoPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                          retransmissionTimes times: Int,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configDeviceInfoPayload,
                   data: "ed01055002" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置心跳包上行配置
    /// - Parameter times: 1~4
    static func wb_configHeartbeatPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                         retransmissionTimes times: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configHeartbeatPayload,
                   data: "ed01055102" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置低电包上行配置
    /// - Parameter times: 1~4
    static func wb_configLowPowerPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                        retransmissionTimes times: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configLowPowerPayload,
                   data: "ed01055202" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置事件信息包上行配置
    /// - Parameter times: 1~4
    static func wb_configEventPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configEventPayloadWithMessageType,
                   data: "ed01055402" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置定位包上行配置
    /// - Parameter times: 1~4
    static func wb_configPositioningPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                           retransmissionTimes times: Int,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configPositioningPayload,
                   data: "ed01055502" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 GPS 极限定位包上行配置
    /// - Parameter times: 1~4
    static func wb_configGPSLimitPayloadWithMessageType(_ type: MKWBSwiftLoRaWANMessageType,
                                                        retransmissionTimes times: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configGPSLimitPayload,
                   data: "ed01055b02" + typeValue + timeValue,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// 配置下行请求定位策略
    static func wb_configDownlinkPositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configDownlinkPositioningStrategyy,
                   data: "ed01060001" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置闲置功能使能
    static func wb_configManDownDetectionStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106700101" : "ed0106700100")
        configData(withTaskID: .configManDownDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Man Down 检测超时时间
    /// - Parameter timeout: 1~120
    static func wb_configManDownDetectionTimeout(_ timeout: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 120 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let timeoutString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        configData(withTaskID: .configManDownDetectionTimeout,
                   data: "ed01067102" + timeoutString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Man Down 定位策略
    static func wb_configManDownPositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKWBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configManDownPositioningStrategyy,
                   data: "ed01067201" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 Man Down 的定位数据上报间隔
    /// - Parameter interval: 10~600
    static func wb_configManDownDetectionReportInterval(_ interval: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configManDownDetectionReportInterval,
                   data: "ed01067302" + intervalString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 ManDown 开始事件开关
    static func wb_configNotifyEventOnManDownStart(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106740101" : "ed0106740100")
        configData(withTaskID: .configNotifyEventOnManDownStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 ManDown 结束事件开关
    static func wb_configNotifyEventOnManDownEnd(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106750101" : "ed0106750100")
        configData(withTaskID: .configNotifyEventOnManDownEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警触发方式
    static func wb_configAlarmTriggerMode(_ mode: MKWBSwiftAlarmTriggerType,
                                          alarmType: MKWBSwiftAlarmType,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let cmd = (alarmType == .alarm1 ? "0680" : "0690")
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1
                                                ? .configAlarm1TriggerMode
                                                : .configAlarm2TriggerMode)
        let modeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "01" + modeString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警退出长按时间
    /// - Parameter time: 5~15
    static func wb_configAlarmExitTime(_ time: Int,
                                       alarmType: MKWBSwiftAlarmType,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        if time < 5 || time > 15 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let cmd = (alarmType == .alarm1 ? "0681" : "0691")
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1
                                                ? .configAlarm1ExitTime
                                                : .configAlarm2ExitTime)
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "01" + timeString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警定位策略
    static func wb_configAlarmPositioningStrategy(_ strategy: MKWBSwiftPositioningStrategy,
                                                  alarmType: MKWBSwiftAlarmType,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let cmd = (alarmType == .alarm1 ? "0682" : "0692")
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1
                                                ? .configAlarm1PositioningStrategy
                                                : .configAlarm2PositioningStrategy)
        let strategyString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "01" + strategyString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警定位上报间隔
    /// - Parameter interval: 10~600
    static func wb_configAlarmReportInterval(_ interval: Int,
                                             alarmType: MKWBSwiftAlarmType,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let cmd = (alarmType == .alarm1 ? "0683" : "0693")
        let taskID: MKWBSwiftTaskOperationID = (alarmType == .alarm1
                                                ? .configAlarm1ReportInterval
                                                : .configAlarm2ReportInterval)
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "02" + intervalString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警开始事件通知
    static func wb_configAlarmEventStart(_ isOn: Bool,
                                         alarmType: MKWBSwiftAlarmType,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        var commandString = ""
        var taskID: MKWBSwiftTaskOperationID = .default
        if alarmType == .alarm1 {
            commandString = (isOn ? "ed0106840101" : "ed0106840100")
            taskID = .configAlarm1EventStart
        } else {
            commandString = (isOn ? "ed0106940101" : "ed0106940100")
            taskID = .configAlarm2EventStart
        }
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警结束事件通知
    static func wb_configAlarmEventEnd(_ isOn: Bool,
                                       alarmType: MKWBSwiftAlarmType,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        var commandString = ""
        var taskID: MKWBSwiftTaskOperationID = .default
        if alarmType == .alarm1 {
            commandString = (isOn ? "ed0106850101" : "ed0106850100")
            taskID = .configAlarm1EventEnd
        } else {
            commandString = (isOn ? "ed0106950101" : "ed0106950100")
            taskID = .configAlarm2EventEnd
        }
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置报警自动退出方式
    static func wb_configAlarmReportingDataLogic(_ logic: MKWBSwiftAlarmReportingDataLogic,
                                                 alarmType: MKWBSwiftAlarmType,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        var cmd = "0686"
        var taskID: MKWBSwiftTaskOperationID = .configAlarm1ReportingDataLogic
        if alarmType == .alarm2 {
            cmd = "0696"
            taskID = .configAlarm2ReportingDataLogic
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(logic.rawValue), byteLen: 1)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置按次数退出状态下定位次数
    /// - Parameter count: 1~255
    static func wb_configAlarmExitByReportMaxCount(_ count: Int,
                                                   alarmType: MKWBSwiftAlarmType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if count < 1 || count > 255 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var cmd = "0687"
        var taskID: MKWBSwiftTaskOperationID = .configAlarm1ExitByReportMaxCount
        if alarmType == .alarm2 {
            cmd = "0697"
            taskID = .configAlarm2ExitByReportMaxCount
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(count), byteLen: 1)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "01" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置按次数退出状态下的上报间隔
    /// - Parameter interval: 10~600
    static func wb_configAlarmExitByReportInterval(_ interval: Int,
                                                   alarmType: MKWBSwiftAlarmType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var cmd = "0688"
        var taskID: MKWBSwiftTaskOperationID = .configAlarm1ExitByReportInterval
        if alarmType == .alarm2 {
            cmd = "0698"
            taskID = .configAlarm2ExitByReportInterval
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "02" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置按超时时间退出状态下时长
    /// - Parameter duration: 10~65535
    static func wb_configAlarmExitByAlarmMaxDuration(_ duration: Int,
                                                     alarmType: MKWBSwiftAlarmType,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if duration < 10 || duration > 65535 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var cmd = "0689"
        var taskID: MKWBSwiftTaskOperationID = .configAlarm1ExitByAlarmMaxDuration
        if alarmType == .alarm2 {
            cmd = "0699"
            taskID = .configAlarm2ExitByAlarmMaxDuration
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "02" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置按超时时间退出状态下的上报间隔
    /// - Parameter interval: 10~600
    static func wb_configAlarmExitByAlarmReportInterval(_ interval: Int,
                                                        alarmType: MKWBSwiftAlarmType,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        var cmd = "068a"
        var taskID: MKWBSwiftTaskOperationID = .configAlarm1ExitByAlarmReportInterval
        if alarmType == .alarm2 {
            cmd = "069a"
            taskID = .configAlarm2ExitByAlarmReportInterval
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: taskID,
                   data: "ed01" + cmd + "02" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// 配置 GPS 极限上传开关
    static func wb_configGpsLimitUploadStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108010101" : "ed0108010100")
        configData(withTaskID: .configGpsLimitUploadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置室外蓝牙定位上报间隔
    /// - Parameter interval: 1~100
    static func wb_configOutdoorBLEReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configOutdoorBLEReportInterval,
                   data: "ed01080801" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置室外 GPS 定位上报间隔
    /// - Parameter interval: 1~14400
    static func wb_configOutdoorGPSReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configOutdoorGPSReportInterval,
                   data: "ed01080902" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位机制
    static func wb_configBluetoothFixMechanism(_ priority: MKWBSwiftBluetoothFixMechanism,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let type = MKWBSwiftSDKDataAdopter.fetchBluetoothFixMechanismString(priority)
        configData(withTaskID: .configBluetoothFixMechanism,
                   data: "ed01082001" + type,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位超时时间
    /// - Parameter timeout: 1~10
    static func wb_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 10 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBlePositioningTimeout,
                   data: "ed01082101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙定位 MAC 数量
    /// - Parameter number: 1~25
    static func wb_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 25 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configBlePositioningNumberOfMac,
                   data: "ed01082201" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置蓝牙 beacon 电压上报开关
    static func wb_configBeaconVoltageReportInBleFixStatus(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108230101" : "ed0108230100")
        configData(withTaskID: .configBeaconVoltageReportInBleFixStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置在 BLE+GPS 策略下上报 BLE 定位失败数据开关
    static func wb_configBleFailureDateReport(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108240101" : "ed0108240100")
        configData(withTaskID: .configBleFailureDateReport,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 GPS 定位超时时间
    /// - Parameter timeout: 30~600
    static func wb_configGPSFixPositioningTimeout(_ timeout: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if timeout < 30 || timeout > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        configData(withTaskID: .configGPSFixPositioningTimeout,
                   data: "ed01083002" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 GPS 定位 PDOP
    /// - Parameter pdop: 5~100
    static func wb_configGPSFixPDOP(_ pdop: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if pdop < 5 || pdop > 100 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        configData(withTaskID: .configGPSFixPDOP,
                   data: "ed01083101" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 L76K_GPS 首次定位额外超时时间
    /// - Parameter duration: 0~600
    static func wb_configGPSFixExtraPositioningDuration(_ duration: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if duration < 0 || duration > 600 {
            failedBlock(MKWBSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        configData(withTaskID: .configGPSFixExtraPositioningDuration,
                   data: "ed01083202" + value,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 配置 L76K_GPS 定位成功时上报卫星信号强度开关
    static func wb_configGPSGNSSStatelliteDataReportStatus(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108330101" : "ed0108330100")
        configData(withTaskID: .configGPSGNSSStatelliteDataReportStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Private method

    private static func configData(withTaskID taskID: MKWBSwiftTaskOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKWBSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKWBSwiftCentralManager.shared.peripheral()?.wb_custom,
                                                         commandData: data,
                                                         successBlock: { returnData in
                                                             let resultDic = returnData["result"] as? [String: Any]
                                                             let success = (resultDic?["success"] as? Bool) ?? false
                                                             if !success {
                                                                 failedBlock(MKWBSwiftError.operation("Set params error"))
                                                                 return
                                                             }
                                                             sucBlock()
                                                         },
                                                         failureBlock: failedBlock)
    }
}
