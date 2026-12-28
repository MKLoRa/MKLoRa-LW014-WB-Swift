//
//  MKWBSwiftDeviceSettingModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKBaseSwiftModule

/// Device Settings 页数据模型（对应 OC `MKWBDeviceSettingModel`）
public class MKWBSwiftDeviceSettingModel: NSObject {

    /// 0:No  1:Low  2:Medium  3:High
    public var vibration: Int = 0

    /// Current Time Zone
    public var timeZone: Int = 0

    /// Low-power Payload
    public var lowPowerPayload: Bool = false

    /// 0:10%  1:20%  2:30%  3:40%  4:50%  5:60%
    public var prompt: Int = 0

    /// Low-power Report Interval
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readVibrationType() {
                self.operationFailedBlock(with: "Read Vibration Type Error", block: failedBlock)
                return
            }
            if !self.readTimeZone() {
                self.operationFailedBlock(with: "Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPrompt() {
                self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayloadInterval() {
                self.operationFailedBlock(with: "Read Low-power Report Interval Error", block: failedBlock)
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
            if !self.configVibrationType() {
                self.operationFailedBlock(with: "Config Vibration Type Error", block: failedBlock)
                return
            }
            if !self.configTimeZone() {
                self.operationFailedBlock(with: "Config Time Zone Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayload() {
                self.operationFailedBlock(with: "Config Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPrompt() {
                self.operationFailedBlock(with: "Config Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayloadInterval() {
                self.operationFailedBlock(with: "Config Low-power Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Interface

    private func readVibrationType() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readVibrationIntensity(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.vibration = MKWBSwiftValue.int(result?["intensity"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationType() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configVibrationIntensityType(MKWBSwiftVibrationIntensityType(rawValue: vibration) ?? .no,
                                                           sucBlock: {
                                                               success = true
                                                               self.semaphore.signal()
                                                           }, failedBlock: { _ in
                                                               self.semaphore.signal()
                                                           })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeZone() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readTimeZone(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeZone = MKWBSwiftValue.int(result?["timeZone"]) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeZone() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configTimeZone(timeZone - 24, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.lowPowerPayload = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configLowPowerPayloadStatus(lowPowerPayload, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.prompt = MKWBSwiftValue.int(result?["prompt"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPrompt() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configLowPowerPrompt(MKWBSwiftLowPowerPrompt(rawValue: prompt) ?? .tenPercent, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayloadInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readLowPowerPayloadInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayloadInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configLowPowerPayloadInterval(Int(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 255
    }
}
