//
//  MKWBSwiftDeviceInfoModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Information 页数据模型（对应 OC `MKWBDeviceInfoModel`）
public class MKWBSwiftDeviceInfoModel: NSObject, MKLoRaSwiftDeviceInfoPageProtocol {

    /// 当前展示设备信息的控制器（weak 持有），用于跳转子页面
    public weak var deviceInfoController: UIViewController?

    /// 软件版本
    public var software = ""

    /// 固件版本
    public var firmware = ""

    /// 硬件版本
    public var hardware = ""

    /// 电池电压，单位mV
    public var voltage = ""

    /// mac地址
    public var macAddress = ""

    /// 产品型号
    public var productMode = ""

    /// 厂商信息
    public var manu = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlock(with: "Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlock(with: "Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlock(with: "Read hardware error", block: failedBlock)
                return
            }
            if !self.readVoltage() {
                self.operationFailedBlock(with: "Read Voltage error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlock(with: "Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlock(with: "Read manu error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceInfoPageShouldHandleFirmwareTap() -> Bool {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKWBSwiftUpdateModel()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
        return true
    }

    public func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {
        let vc = MKLoRaSwiftDebuggerController()
        let debuggerModel = MKWBSwiftDebuggerModel()
        debuggerModel.macAddress = macAddress
        vc.pageProtocol = debuggerModel
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidTripleTap() {
        let vc = MKWBSwiftSelftestController()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - interface

    private func readMacAddress() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readMacAddress(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.macAddress = MKWBSwiftValue.string(result?["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.productMode = MKWBSwiftValue.string(result?["modeID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readSoftware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.software = MKWBSwiftValue.string(result?["software"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readFirmware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.firmware = MKWBSwiftValue.string(result?["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readHardware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.hardware = MKWBSwiftValue.string(result?["hardware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVoltage() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readBatteryVoltage(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.voltage = MKWBSwiftValue.string(result?["voltage"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readManufacturer(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.manu = MKWBSwiftValue.string(result?["manufacturer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
