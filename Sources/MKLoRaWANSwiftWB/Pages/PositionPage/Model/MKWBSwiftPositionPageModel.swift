//
//  MKWBSwiftPositionPageModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule

/// Positioning Strategy 页数据模型（对应 OC `MKWBPositionPageModel`）
public class MKWBSwiftPositionPageModel: NSObject {

    /// GPS Extreme Mode
    public var gpsExtremeMode: Bool = false

    /// Beacon Voltage Report in Bluetooth Fix
    public var bleFix: Bool = false

    /// BLE Failure Date Report
    public var bleFailure: Bool = false

    /// GNSS Statellite Data Report When Fix Sucessful（V1.0.7）
    public var GNSS: Bool = false

    private let readQueue = DispatchQueue(label: "PositioningStrategyQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readGpsLimitUploadStatus() {
                self.operationFailedBlock(with: "Read Gps Limit Upload Status Error", block: failedBlock)
                return
            }

            if !self.readBluetoothFix() {
                self.operationFailedBlock(with: "Read Beacon Voltage Report in Bluetooth Fix Error", block: failedBlock)
                return
            }

            if !self.readBluetoothFailureReport() {
                self.operationFailedBlock(with: "Read BLE Failure Date Report Error", block: failedBlock)
                return
            }

            if MKWBSwiftConnectModel.shared.isV107 {
                if !self.readGNSSStatellite() {
                    self.operationFailedBlock(with: "Read GNSS Statellite Data Report When Fix Sucessful Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configGpsLimitUploadStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configGpsLimitStatus(isOn) {
                self.operationFailedBlock(with: "Config Gps Limit Upload Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configBeaconVoltageStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBluetoothFix(isOn) {
                self.operationFailedBlock(with: "Config Beacon Voltage Report in Bluetooth Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configBeaconFailureStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBluetoothFailureReport(isOn) {
                self.operationFailedBlock(with: "Config BLE Failure Date Report Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configGPSGNSSStatelliteDataReportStatus(_ isOn: Bool,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configGNSSStatellite(isOn) {
                self.operationFailedBlock(with: "Config BLE Failure Date Report Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readGpsLimitUploadStatus() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readGpsLimitUploadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.gpsExtremeMode = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsLimitStatus(_ isOn: Bool) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configGpsLimitUploadStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBluetoothFix() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readBeaconVoltageReportInBleFix(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.bleFix = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBluetoothFix(_ isOn: Bool) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configBeaconVoltageReportInBleFixStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBluetoothFailureReport() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readBleFailureDateReport(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.bleFailure = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBluetoothFailureReport(_ isOn: Bool) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configBleFailureDateReport(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGNSSStatellite() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readGPSGNSSStatelliteDataReportStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.GNSS = MKWBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGNSSStatellite(_ isOn: Bool) -> Bool {
        var success = false
        MKWBSwiftInterface.wb_configGPSGNSSStatelliteDataReportStatus(isOn, sucBlock: {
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
            let error = NSError(domain: "PositioningStrategy",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
