//
//  MKWBSwiftAlarmFunctionModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule

/// Alarm Function 页数据模型（对应 OC `MKWBAlarmFunctionModel`）
/// 固件 < V1.0.7 时使用，一页同时配置 Alarm1、Alarm2
public class MKWBSwiftAlarmFunctionModel: NSObject {

    /// 0~19
    public var alarm1TriggerMode: Int = 0

    /// 5~15
    public var exitAlarm1Time: String = ""

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var alarm1Strategy: Int = 0

    /// 10~600
    public var alarm1ReportInterval: String = ""

    /// Notify Event On Alarm1 Start
    public var alarm1Start: Bool = false

    /// Notify Event On Alarm1 End
    public var alarm1End: Bool = false

    /// 0~19
    public var alarm2TriggerMode: Int = 0

    /// 5~15
    public var exitAlarm2Time: String = ""

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var alarm2Strategy: Int = 0

    /// 10~600
    public var alarm2ReportInterval: String = ""

    /// Notify Event On Alarm2 Start
    public var alarm2Start: Bool = false

    /// Notify Event On Alarm2 End
    public var alarm2End: Bool = false

    private let readQueue = DispatchQueue(label: "AlarmFunctionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAlarmTriggerMode(.alarm1) {
                self.operationFailedBlock(with: "Read Alarm1 Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readExitAlarmTime(.alarm1) {
                self.operationFailedBlock(with: "Read Exit Alarm1 Time Error", block: failedBlock)
                return
            }
            if !self.readStrategy(.alarm1) {
                self.operationFailedBlock(with: "Read Alarm1 Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval(.alarm1) {
                self.operationFailedBlock(with: "Read Alarm1 Report Interval Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmStart(.alarm1) {
                self.operationFailedBlock(with: "Read Notify Event On Alarm1 Start Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmEnd(.alarm1) {
                self.operationFailedBlock(with: "Read Notify Event On Alarm1 End Error", block: failedBlock)
                return
            }
            if !self.readAlarmTriggerMode(.alarm2) {
                self.operationFailedBlock(with: "Read Alarm2 Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readExitAlarmTime(.alarm2) {
                self.operationFailedBlock(with: "Read Exit Alarm2 Time Error", block: failedBlock)
                return
            }
            if !self.readStrategy(.alarm2) {
                self.operationFailedBlock(with: "Read Alarm2 Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval(.alarm2) {
                self.operationFailedBlock(with: "Read Alarm2 Report Interval Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmStart(.alarm2) {
                self.operationFailedBlock(with: "Read Notify Event On Alarm2 Start Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmEnd(.alarm2) {
                self.operationFailedBlock(with: "Read Notify Event On Alarm2 End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAlarmTriggerMode(.alarm1) {
                self.operationFailedBlock(with: "Config Alarm1 Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configExitAlarmTime(.alarm1) {
                self.operationFailedBlock(with: "Config Exit Alarm1 Time Error", block: failedBlock)
                return
            }
            if !self.configStrategy(.alarm1) {
                self.operationFailedBlock(with: "Config Alarm1 Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval(.alarm1) {
                self.operationFailedBlock(with: "Config Alarm1 Report Interval Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmStart(.alarm1) {
                self.operationFailedBlock(with: "Config Notify Event On Alarm1 Start Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmEnd(.alarm1) {
                self.operationFailedBlock(with: "Config Notify Event On Alarm1 End Error", block: failedBlock)
                return
            }
            if !self.configAlarmTriggerMode(.alarm2) {
                self.operationFailedBlock(with: "Config Alarm2 Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configExitAlarmTime(.alarm2) {
                self.operationFailedBlock(with: "Config Exit Alarm2 Time Error", block: failedBlock)
                return
            }
            if !self.configStrategy(.alarm2) {
                self.operationFailedBlock(with: "Config Alarm2 Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval(.alarm2) {
                self.operationFailedBlock(with: "Config Alarm2 Report Interval Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmStart(.alarm2) {
                self.operationFailedBlock(with: "Config Notify Event On Alarm2 Start Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmEnd(.alarm2) {
                self.operationFailedBlock(with: "Config Notify Event On Alarm2 End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAlarmTriggerMode(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmTriggerMode(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.alarm1TriggerMode = MKWBSwiftValue.int(result?["mode"])
            } else {
                self.alarm2TriggerMode = MKWBSwiftValue.int(result?["mode"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlarmTriggerMode(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let mode = (alarmType == .alarm1 ? alarm1TriggerMode : alarm2TriggerMode)
        var success = false
        MKWBSwiftInterface.wb_configAlarmTriggerMode(MKWBSwiftAlarmTriggerType(rawValue: mode) ?? .singleClick,
                                                     alarmType: alarmType,
                                                     sucBlock: {
                                                         success = true
                                                         self.semaphore.signal()
                                                     }, failedBlock: { _ in
                                                         self.semaphore.signal()
                                                     })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitAlarmTime(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitTime(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.exitAlarm1Time = MKWBSwiftValue.string(result?["time"])
            } else {
                self.exitAlarm2Time = MKWBSwiftValue.string(result?["time"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitAlarmTime(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let time = (alarmType == .alarm1 ? exitAlarm1Time : exitAlarm2Time)
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitTime(Int(time) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStrategy(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmPositioningStrategy(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.alarm1Strategy = MKWBSwiftValue.int(result?["strategy"])
            } else {
                self.alarm2Strategy = MKWBSwiftValue.int(result?["strategy"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let strategy = (alarmType == .alarm1 ? alarm1Strategy : alarm2Strategy)
        var success = false
        MKWBSwiftInterface.wb_configAlarmPositioningStrategy(MKWBSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
                                                             alarmType: alarmType,
                                                             sucBlock: {
                                                                 success = true
                                                                 self.semaphore.signal()
                                                             }, failedBlock: { _ in
                                                                 self.semaphore.signal()
                                                             })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.alarm1ReportInterval = MKWBSwiftValue.string(result?["interval"])
            } else {
                self.alarm2ReportInterval = MKWBSwiftValue.string(result?["interval"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let interval = (alarmType == .alarm1 ? alarm1ReportInterval : alarm2ReportInterval)
        var success = false
        MKWBSwiftInterface.wb_configAlarmReportInterval(Int(interval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyAlarmStart(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmEventStart(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.alarm1Start = MKWBSwiftValue.bool(result?["isOn"])
            } else {
                self.alarm2Start = MKWBSwiftValue.bool(result?["isOn"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyAlarmStart(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let isOn = (alarmType == .alarm1 ? alarm1Start : alarm2Start)
        var success = false
        MKWBSwiftInterface.wb_configAlarmEventStart(isOn, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyAlarmEnd(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmEventEnd(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            if alarmType == .alarm1 {
                self.alarm1End = MKWBSwiftValue.bool(result?["isOn"])
            } else {
                self.alarm2End = MKWBSwiftValue.bool(result?["isOn"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyAlarmEnd(_ alarmType: MKWBSwiftAlarmType) -> Bool {
        let isOn = (alarmType == .alarm1 ? alarm1End : alarm2End)
        var success = false
        MKWBSwiftInterface.wb_configAlarmEventEnd(isOn, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "AlarmFunctionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(exitAlarm1Time) || (Int(exitAlarm1Time) ?? 0) < 5 || (Int(exitAlarm1Time) ?? 0) > 15 {
            return false
        }
        if !MKValid.isStringValid(alarm1ReportInterval)
            || (Int(alarm1ReportInterval) ?? 0) < 10
            || (Int(alarm1ReportInterval) ?? 0) > 600 {
            return false
        }
        if !MKValid.isStringValid(exitAlarm2Time) || (Int(exitAlarm2Time) ?? 0) < 5 || (Int(exitAlarm2Time) ?? 0) > 15 {
            return false
        }
        if !MKValid.isStringValid(alarm2ReportInterval)
            || (Int(alarm2ReportInterval) ?? 0) < 10
            || (Int(alarm2ReportInterval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
