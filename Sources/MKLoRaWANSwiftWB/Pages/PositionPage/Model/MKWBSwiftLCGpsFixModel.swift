//
//  MKWBSwiftLCGpsFixModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// GPS Fix 页数据模型（对应 OC `MKWBLCGpsFixModel`）
public class MKWBSwiftLCGpsFixModel: NSObject, MKLoRaSwiftLCGpsFixPageProtocol {

    /// Positioning Timeout
    public var timeout: String = ""

    /// PDOP
    public var pdop: String = ""

    /// Extra Positioning Duration
    public var duration: String?

    // MARK: - 输入范围提示

    /// V1.0.7 起最小值为 5，之前为 25
    public var pdopRangeText: String {
        MKWBSwiftConnectModel.shared.isV107 ? "5 ~ 100" : "25 ~ 100"
    }

    /// V1.0.7 起最小值为 0，之前为 30
    public var durationRangeText: String {
        MKWBSwiftConnectModel.shared.isV107 ? "0 ~ 600" : "30 ~ 600"
    }

    private let readQueue = DispatchQueue(label: "LCGpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.readPDOP() {
                self.operationFailedBlock(with: "Read PDOP Error", block: failedBlock)
                return
            }

            if !self.readDuration() {
                self.operationFailedBlock(with: "Read Duration Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.configPDOP() {
                self.operationFailedBlock(with: "Config PDOP Error", block: failedBlock)
                return
            }

            if !self.configDuration() {
                self.operationFailedBlock(with: "Config Duration Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPositioningTimeout() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readGPSFixPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKValid.safeString(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configGPSFixPositioningTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPDOP() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readGPSFixPDOP(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pdop = MKValid.safeString(result?["pdop"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOP() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configGPSFixPDOP(Int(pdop) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDuration() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readGPSFixExtraPositioningDuration(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.duration = MKValid.safeString(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDuration() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configGPSFixExtraPositioningDuration(Int(duration ?? "") ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "LCGpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 30 || (Int(timeout) ?? 0) > 600 {
            return false
        }
        let minPdop = MKWBSwiftConnectModel.shared.isV107 ? 5 : 25
        if !MKValid.isStringValid(pdop) || (Int(pdop) ?? 0) < minPdop || (Int(pdop) ?? 0) > 100 {
            return false
        }
        let minDuration = MKWBSwiftConnectModel.shared.isV107 ? 0 : 30
        let durationValue = Int(duration ?? "") ?? 0
        if !MKValid.isStringValid(duration ?? "") || durationValue < minDuration || durationValue > 600 {
            return false
        }
        return true
    }
}
