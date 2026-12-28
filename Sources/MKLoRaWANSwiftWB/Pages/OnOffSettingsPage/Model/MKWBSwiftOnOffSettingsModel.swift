//
//  MKWBSwiftOnOffSettingsModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKBaseSwiftModule

/// ON/OFF Settings 页数据模型（对应 OC `MKWBOnOffSettingsModel`）
public class MKWBSwiftOnOffSettingsModel: NSObject {

    /// Shut-Down Payload
    public var shutDownPayload: Bool = false

    /// OFF By Button
    public var offByButton: Bool = false

    /// Auto Power On
    public var autoPowerOn: Bool = false

    private let readQueue = DispatchQueue(label: "OnOffSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }
            if !self.readOffByButton() {
                self.operationFailedBlock(with: "Read Off By Button Error", block: failedBlock)
                return
            }
            if !self.readAutoPowerOn() {
                self.operationFailedBlock(with: "Read Auto Power On Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Interface

    private func readShutDownPayload() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.shutDownPayload = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOffByButton() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readHallPowerOffStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.offByButton = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAutoPowerOn() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readAutoPowerOnAfterCharging(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.autoPowerOn = MKWBSwiftValue.bool(result?["isOn"])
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
            let error = NSError(domain: "OnOffSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
