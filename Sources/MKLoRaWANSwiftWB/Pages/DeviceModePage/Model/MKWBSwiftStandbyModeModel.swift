//
//  MKWBSwiftStandbyModeModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Standby Mode 页数据模型（对应 OC `MKWBStandbyModeModel`）
public class MKWBSwiftStandbyModeModel: NSObject, MKLoRaSwiftStandbyModePageProtocol {

    /// 0:BLE  1:GPS  2:BLE+GPS  3:BLE*GPS
    public var strategy: Int = 0

    private let readQueue = DispatchQueue(label: "StandbyModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readStandbyModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKWBSwiftPositioningStrategy(rawValue: self.strategy) ?? .ble
        MKWBSwiftInterface.wb_configStandbyModePositioningStrategy(strategy, sucBlock: {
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
            let error = NSError(domain: "StandbyModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
