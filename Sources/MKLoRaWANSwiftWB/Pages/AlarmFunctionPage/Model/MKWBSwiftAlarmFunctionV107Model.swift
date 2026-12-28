//
//  MKWBSwiftAlarmFunctionV107Model.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule

/// Alarm Settings 页数据模型（对应 OC `MKWBAlarmFunctionV107Model`）
/// 固件 >= V1.0.7 时使用，单个报警类型的独立配置页
public class MKWBSwiftAlarmFunctionV107Model: NSObject {

    /// 0~19
    public var alarmTriggerMode: Int = 0

    /// 5~15
    public var exitAlarmTime: String = ""

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var alarmStrategy: Int = 0

    /// 0:Continuous alarm 1:Exit by report count 2:Exit by alarm duration
    public var logic: Int = 0

    /// Notify Event On Alarm Start
    public var alarmStart: Bool = false

    /// Notify Event On Alarm End
    public var alarmEnd: Bool = false

    /// Continuous Alarm Settings - Report Interval，1~1440
    public var continuousInterval: String = ""

    /// Exit By Report Count Settings - Max. Report Count，1~255
    public var exitByReportCount: String = ""

    /// Exit By Report Count Settings - Report Interval，10~600
    public var exitByReportInterval: String = ""

    /// Exit By Alarm Duration Settings - Max. Alarm Duration，10~65535
    public var exitByAlarmDuration: String = ""

    /// Exit By Alarm Duration Settings - Report Interval，10~600
    public var exitByAlarmReportInterval: String = ""

    /// 0:Alarm1 1:Alarm2
    private let alarmType: MKWBSwiftAlarmType

    private let readQueue = DispatchQueue(label: "AlarmFunctionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init(alarmType: Int) {
        self.alarmType = MKWBSwiftAlarmType(rawValue: alarmType) ?? .alarm1
        super.init()
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAlarmTriggerMode() {
                self.operationFailedBlock(with: "Read Alarm Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readExitAlarmTime() {
                self.operationFailedBlock(with: "Read Exit Alarm Time Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Alarm Strategy Error", block: failedBlock)
                return
            }
            if !self.readLogic() {
                self.operationFailedBlock(with: "Read Alarm Reporting Data Logic Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmStart() {
                self.operationFailedBlock(with: "Read Notify Event On Alarm Start Error", block: failedBlock)
                return
            }
            if !self.readNotifyAlarmEnd() {
                self.operationFailedBlock(with: "Read Notify Event On Alarm End Error", block: failedBlock)
                return
            }
            if !self.readContinuousReportInterval() {
                self.operationFailedBlock(with: "Read Continuous Alarm Report Interval Error", block: failedBlock)
                return
            }
            if !self.readExitByReportMaxCount() {
                self.operationFailedBlock(with: "Read EXit By Report Max Count Error", block: failedBlock)
                return
            }
            if !self.readExitByReportMaxInterval() {
                self.operationFailedBlock(with: "Read Exit By Report Max Interval Error", block: failedBlock)
                return
            }
            if !self.readExitByAlarmDuration() {
                self.operationFailedBlock(with: "Read Exit By Alarm Duration Error", block: failedBlock)
                return
            }
            if !self.readExitByAlarmReportInterval() {
                self.operationFailedBlock(with: "Read Exit By Alarm Report Interval Error", block: failedBlock)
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
            if !self.configAlarmTriggerMode() {
                self.operationFailedBlock(with: "Config Alarm Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configExitAlarmTime() {
                self.operationFailedBlock(with: "Config Exit Alarm Time Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Alarm Strategy Error", block: failedBlock)
                return
            }
            if !self.configLogic() {
                self.operationFailedBlock(with: "Config Alarm Reporting Data Logic Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmStart() {
                self.operationFailedBlock(with: "Config Notify Event On Alarm Start Error", block: failedBlock)
                return
            }
            if !self.configNotifyAlarmEnd() {
                self.operationFailedBlock(with: "Config Notify Event On Alarm End Error", block: failedBlock)
                return
            }
            if !self.configContinuousReportInterval() {
                self.operationFailedBlock(with: "Config Continuous Alarm Report Interval Error", block: failedBlock)
                return
            }
            if !self.configExitByReportMaxCount() {
                self.operationFailedBlock(with: "Config EXit By Report Max Count Error", block: failedBlock)
                return
            }
            if !self.configExitByReportMaxInterval() {
                self.operationFailedBlock(with: "Config EXit By Report Max Interval Error", block: failedBlock)
                return
            }
            if !self.configExitByAlarmDuration() {
                self.operationFailedBlock(with: "Config Exit By Alarm Duration Error", block: failedBlock)
                return
            }
            if !self.configExitByAlarmReportInterval() {
                self.operationFailedBlock(with: "Config Exit By Alarm Report Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAlarmTriggerMode() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmTriggerMode(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmTriggerMode = MKWBSwiftValue.int(result?["mode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlarmTriggerMode() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmTriggerMode(MKWBSwiftAlarmTriggerType(rawValue: alarmTriggerMode) ?? .singleClick,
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

    private func readExitAlarmTime() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitTime(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitAlarmTime = MKWBSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitAlarmTime() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitTime(Int(exitAlarmTime) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStrategy() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmPositioningStrategy(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmStrategy = MKWBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmPositioningStrategy(MKWBSwiftPositioningStrategy(rawValue: alarmStrategy) ?? .ble,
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

    private func readLogic() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmReportingDataLogicWithType(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.logic = MKWBSwiftValue.int(result?["logic"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLogic() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmReportingDataLogic(MKWBSwiftAlarmReportingDataLogic(rawValue: logic) ?? .continuousAlarm,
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

    private func readNotifyAlarmStart() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmEventStart(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmStart = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyAlarmStart() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmEventStart(alarmStart, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyAlarmEnd() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmEventEnd(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmEnd = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyAlarmEnd() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmEventEnd(alarmEnd, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readContinuousReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.continuousInterval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configContinuousReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmReportInterval(Int(continuousInterval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByReportMaxCount() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitByReportMaxCountWithType(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitByReportCount = MKWBSwiftValue.string(result?["count"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByReportMaxCount() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitByReportMaxCount(Int(exitByReportCount) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByReportMaxInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitByReportIntervalWithType(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitByReportInterval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByReportMaxInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitByReportInterval(Int(exitByReportInterval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByAlarmDuration() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitByAlarmMaxDurationWithType(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitByAlarmDuration = MKWBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByAlarmDuration() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitByAlarmMaxDuration(Int(exitByAlarmDuration) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByAlarmReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAlarmExitByAlarmReportIntervalWithType(alarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitByAlarmReportInterval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByAlarmReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configAlarmExitByAlarmReportInterval(Int(exitByAlarmReportInterval) ?? 0, alarmType: alarmType, sucBlock: {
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
        if !MKValid.isStringValid(exitAlarmTime) || (Int(exitAlarmTime) ?? 0) < 5 || (Int(exitAlarmTime) ?? 0) > 15 {
            return false
        }
        if !MKValid.isStringValid(continuousInterval)
            || (Int(continuousInterval) ?? 0) < 1
            || (Int(continuousInterval) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(exitByReportCount)
            || (Int(exitByReportCount) ?? 0) < 1
            || (Int(exitByReportCount) ?? 0) > 255 {
            return false
        }
        if !MKValid.isStringValid(exitByReportInterval)
            || (Int(exitByReportInterval) ?? 0) < 10
            || (Int(exitByReportInterval) ?? 0) > 600 {
            return false
        }
        if !MKValid.isStringValid(exitByAlarmDuration)
            || (Int(exitByAlarmDuration) ?? 0) < 10
            || (Int(exitByAlarmDuration) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(exitByAlarmReportInterval)
            || (Int(exitByAlarmReportInterval) ?? 0) < 10
            || (Int(exitByAlarmReportInterval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
