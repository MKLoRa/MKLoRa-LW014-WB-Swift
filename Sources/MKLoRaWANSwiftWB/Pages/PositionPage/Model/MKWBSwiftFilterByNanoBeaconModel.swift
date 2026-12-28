//
//  MKWBSwiftFilterByNanoBeaconModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// NanoBeacon Info Filter 页数据模型（对应 OC `MKWBFilterByNanoBeaconModel`）
public class MKWBSwiftFilterByNanoBeaconModel: NSObject, MKLoRaSwiftFilterByNanoPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    /// 0: All  1: Normal Adv Type  2: Trigger Adv Type
    public var advType: Int = 0

    /// 0: All  1: No Alarm  2: Cut-off Alarm  3: Button Alarm  4: Button Alarm and Cut-off Alarm
    public var triggerStatus: Int = 0

    private let readQueue = DispatchQueue(label: "FilterByNanoBeaconQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readFilterAdvType() {
                self.operationFailedBlock(with: "Read Adv Type Error", block: failedBlock)
                return
            }

            if !self.readTriggerStatus() {
                self.operationFailedBlock(with: "Read Trigger Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configFilterAdvType() {
                self.operationFailedBlock(with: "Config Adv Type Error", block: failedBlock)
                return
            }

            if !self.configTriggerStatus() {
                self.operationFailedBlock(with: "Config Trigger Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readFilterByNanoBeaconStatus(sucBlock: { returnData in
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

    private func configFilterStatus() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configFilterByNanoBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterAdvType() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readFilterByNanoBeaconAdvType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advType = MKWBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterAdvType() -> Bool {
        var success = false
        let type = MKWBSwiftNanoBeaconAdvType(rawValue: advType) ?? .all
        MKWBSwiftInterface.wb_configFilterByNanoBeaconAdvType(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTriggerStatus() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readFilterByNanoBeaconTriggerStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.triggerStatus = MKWBSwiftValue.int(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTriggerStatus() -> Bool {
        var success = false
        let status = MKWBSwiftNanoBeaconTriggerStatus(rawValue: triggerStatus) ?? .all
        MKWBSwiftInterface.wb_configFilterByNanoBeaconTriggerStatus(status, sucBlock: {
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
            let error = NSError(domain: "FilterByNanoBeaconParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
