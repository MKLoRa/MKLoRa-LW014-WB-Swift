//
//  MKWBSwiftLoRaAppSettingModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa Application 设置页面数据模型（对应 OC `MKWBLoRaAppSettingModel`）
public class MKWBSwiftLoRaAppSettingModel: MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval: String = ""

    public var checkInterval: String = ""

    private let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftApplicationPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Read Network Check Interval Error", block: failedBlock)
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
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Config Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 对应 OC `pushToMessageTypePageFromController:`
    public func pushToMessageTypePage(from controller: UIViewController) {
        MainActor.assumeIsolated {
            let vc = MKWBSwiftMessageTypeController()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - interface

    private func readTimeSyncInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeSyncInterval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeSyncInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configTimeSyncInterval(Int(timeSyncInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNetworkCheckInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readLorawanNetworkCheckInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.checkInterval = MKWBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNetworkCheckInterval() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configLorawanNetworkCheckInterval(Int(checkInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeSyncInterval)
            || (Int(timeSyncInterval) ?? 0) < 0
            || (Int(timeSyncInterval) ?? 0) > 255 {
            return false
        }
        if !MKValid.isStringValid(checkInterval)
            || (Int(checkInterval) ?? 0) < 0
            || (Int(checkInterval) ?? 0) > 255 {
            return false
        }
        return true
    }
}
