//
//  MKWBSwiftIndicatorSettingsModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule

/// Indicator Settings 页数据模型（对应 OC `MKWBIndicatorSettingsModel`）
public class MKWBSwiftIndicatorSettingsModel: NSObject, MKWBSwiftIndicatorSettingsProtocol {

    /// V1.0.7
    public var supportDeviceState: Bool = false

    public var lowPower: Bool = false

    public var charging: Bool = false

    public var fullCharge: Bool = false

    public var broadcast: Bool = false

    public var networkCheck: Bool = false

    public var inFix: Bool = false

    public var fixSuccessful: Bool = false

    public var failToFix: Bool = false

    /// V1.0.7 之后支持
    public var deviceState: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any]
            self.lowPower = MKWBSwiftValue.bool(settings?["lowPower"])
            self.charging = MKWBSwiftValue.bool(settings?["charging"])
            self.fullCharge = MKWBSwiftValue.bool(settings?["fullCharge"])
            self.networkCheck = MKWBSwiftValue.bool(settings?["networkCheck"])
            self.inFix = MKWBSwiftValue.bool(settings?["inFix"])
            self.fixSuccessful = MKWBSwiftValue.bool(settings?["fixSuccessful"])
            self.failToFix = MKWBSwiftValue.bool(settings?["failToFix"])
            self.broadcast = MKWBSwiftValue.bool(settings?["broadcast"])
            self.deviceState = MKWBSwiftValue.bool(settings?["deviceState"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
