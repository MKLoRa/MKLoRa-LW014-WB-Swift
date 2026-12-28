//
//  MKWBSwiftAxisSettingDataModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 3-Axis Settings 页数据模型（对应 OC `MKWBAxisSettingDataModel`）
public class MKWBSwiftAxisSettingDataModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    /// Wakeup Threshold
    public var wakeupThreshold: String = ""

    /// Wakeup Duration
    public var wakeupDuration: String = ""

    /// Motion Threshold
    public var motionThreshold: String = ""

    /// Motion Duration
    public var motionDuration: String = ""

    private let readQueue = DispatchQueue(label: "axisSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftAxisSettingPageProtocol

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupConditions() {
                self.operationFailedBlock(with: "Read Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.readMotionConditions() {
                self.operationFailedBlock(with: "Read Motion Conditions Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configWakeupConditions() {
                self.operationFailedBlock(with: "Config Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.configMotionConditions() {
                self.operationFailedBlock(with: "Config Motion Conditions Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readWakeupConditions() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupThreshold = MKWBSwiftValue.string(result?["threshold"])
            self.wakeupDuration = MKWBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupConditions() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configThreeAxisWakeupConditions(Int(wakeupThreshold) ?? 0,
                                                             duration: Int(wakeupDuration) ?? 0,
                                                             sucBlock: {
                                                                 success = true
                                                                 self.semaphore.signal()
                                                             }, failedBlock: { _ in
                                                                 self.semaphore.signal()
                                                             })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionConditions() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionThreshold = MKWBSwiftValue.string(result?["threshold"])
            self.motionDuration = MKWBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionConditions() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configThreeAxisMotionParameters(Int(motionThreshold) ?? 0,
                                                             duration: Int(motionDuration) ?? 0,
                                                             sucBlock: {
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
            let error = NSError(domain: "axisSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        guard MKValid.isStringValid(wakeupThreshold), let wakeupThresholdValue = Int(wakeupThreshold) else {
            return false
        }
        if wakeupThresholdValue < 1 || wakeupThresholdValue > 20 {
            return false
        }
        guard MKValid.isStringValid(wakeupDuration), let wakeupDurationValue = Int(wakeupDuration) else {
            return false
        }
        if wakeupDurationValue < 1 || wakeupDurationValue > 10 {
            return false
        }
        guard MKValid.isStringValid(motionThreshold), let motionThresholdValue = Int(motionThreshold) else {
            return false
        }
        if motionThresholdValue < 10 || motionThresholdValue > 250 {
            return false
        }
        guard MKValid.isStringValid(motionDuration), let motionDurationValue = Int(motionDuration) else {
            return false
        }
        if motionDurationValue < 1 || motionDurationValue > 50 {
            return false
        }

        return true
    }
}
