//
//  MKWBSwiftManDownModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule

/// ManDown Detection 页数据模型（对应 OC `MKWBManDownDataModel`）
public class MKWBSwiftManDownModel: NSObject {

    /// Man Down Detection
    public var isOn: Bool = false

    /// Detection Timeout，1~120
    public var timeout: String = ""

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var strategy: Int = 0

    /// Report Interval，10~600
    public var interval: String = ""

    /// Notify Event On Man Down Start
    public var startIsOn: Bool = false

    /// Notify Event On Man Down End
    public var endIsOn: Bool = false

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.readDetectionTimeout() {
                self.operationFailedBlock(with: "Read Man Down Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.readDetectionReportInterval() {
                self.operationFailedBlock(with: "Read Man Down Detection Report Interval Error", block: failedBlock)
                return
            }
            if !self.readNotifyEventOnManDownStart() {
                self.operationFailedBlock(with: "Read Notify Event On Man Down Start Error", block: failedBlock)
                return
            }
            if !self.readNotifyEventOnManDownEnd() {
                self.operationFailedBlock(with: "Read Notify Event On Man Down End Error", block: failedBlock)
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
            if !self.configManDownDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.configDetectionTimeout() {
                self.operationFailedBlock(with: "Config Man Down Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.configDetectionReportInterval() {
                self.operationFailedBlock(with: "Config Man Down Detection Report Interval Error", block: failedBlock)
                return
            }
            if !self.configNotifyEventOnManDownStart() {
                self.operationFailedBlock(with: "Config Notify Event On Man Down Start Error", block: failedBlock)
                return
            }
            if !self.configNotifyEventOnManDownEnd() {
                self.operationFailedBlock(with: "Config Notify Event On Man Down End Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readManDownDetection() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readManDownDetection(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configManDownDetection() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configManDownDetectionStatus(isOn, sucBlock: {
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
        MKWBSwiftInterface.wb_readManDownDetectionStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKWBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configManDownPositioningStrategy(MKWBSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
                                                               sucBlock: {
                                                                   success = true
                                                                   self.semaphore.signal()
                                                               }, failedBlock: { _ in
                                                                   self.semaphore.signal()
                                                               })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionTimeout() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readManDownDetectionTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKWBSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetectionTimeout() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configManDownDetectionTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readManDownDetectionReportInterval(sucBlock: { returnData in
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

    private func configDetectionReportInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configManDownDetectionReportInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventOnManDownStart() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readNotifyEventOnManDownStart(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.startIsOn = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnManDownStart() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configNotifyEventOnManDownStart(startIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventOnManDownEnd() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readNotifyEventOnManDownEnd(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.endIsOn = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnManDownEnd() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configNotifyEventOnManDownEnd(endIsOn, sucBlock: {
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
            let error = NSError(domain: "manDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 120 {
            return false
        }
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
