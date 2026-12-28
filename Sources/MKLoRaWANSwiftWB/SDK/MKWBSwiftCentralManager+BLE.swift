//
//  MKWBSwiftCentralManager+BLE.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKWBSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let dataModel = self.parseModel(with: advertisementData, peripheral: peripheral)
            guard !dataModel.isEmpty else {
                return
            }
            DispatchQueue.main.async {
                self.delegate?.mk_wb_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_wb_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_wb_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127 else {
            return [:]
        }
        guard let serviceData = advertisementData.serviceData,
              let manufacturerData = serviceData[CBUUID(string: "AA1C")],
              manufacturerData.count == 21 else {
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(manufacturerData)
        guard content.count >= 42 else { return [:] }

        let deviceType = content.bleSubstring(from: 0, length: 2)

        let tempMac = content.bleSubstring(from: 2, length: 12).uppercased()
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.bleSubstring(from: 0, length: 2),
                                tempMac.bleSubstring(from: 2, length: 2),
                                tempMac.bleSubstring(from: 4, length: 2),
                                tempMac.bleSubstring(from: 6, length: 2),
                                tempMac.bleSubstring(from: 8, length: 2),
                                tempMac.bleSubstring(from: 10, length: 2))

        let voltage = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 14, length: 4))
        let lowPower = (content.bleSubstring(from: 18, length: 2) == "01")
        let needPassword = (content.bleSubstring(from: 20, length: 2) == "01")
        let idle = (content.bleSubstring(from: 22, length: 2) == "01")
        let workMode = content.bleSubstring(from: 24, length: 2)
        let deveui = content.bleSubstring(from: 26, length: 16)

        logToLocal("扫描到设备:" + content)

        let txPower: Any = (advertisementData.txPowerLevel != nil ? advertisementData.txPowerLevel! : "")
        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "txPower": txPower,
            "deviceType": deviceType,
            "voltage": voltage,
            "macAddress": macAddress,
            "needPassword": needPassword,
            "lowPower": lowPower,
            "idle": idle,
            "workMode": workMode,
            "deveui": deveui,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKWBSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_wb_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_wb_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKWBSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA05") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard content.count >= 12 else { return }
            NotificationCenter.default.post(name: .mk_wb_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": content.bleSubstring(from: 10, length: 2)])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA04") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_wb_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
