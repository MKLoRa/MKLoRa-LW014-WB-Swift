//
//  MKWBSwiftScanPageModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

/// 扫描页面数据模型（对应 OC `MKWBScanPageModel`）
public class MKWBSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    /// 设备类型
    public var deviceType: String = ""

    public var macAddress: String = ""

    /// 电压，v
    public var voltage: String = ""

    /// 低电模式
    public var lowPower: Bool = false

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 是否可连接
    public var connectable: Bool = false

    public var txPower: Int = 0

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKWBSwiftScanPageModel {
        let dataModel = MKWBSwiftScanPageModel()
        dataModel.rssi = MKWBSwiftValue.int(dictionary["rssi"])
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = MKWBSwiftValue.string(dictionary["deviceName"])
        dataModel.deviceType = MKWBSwiftValue.string(dictionary["deviceType"])
        dataModel.macAddress = MKWBSwiftValue.string(dictionary["macAddress"])
        dataModel.voltage = MKWBSwiftValue.string(dictionary["voltage"])
        dataModel.lowPower = MKWBSwiftValue.bool(dictionary["lowPower"])
        dataModel.needPassword = MKWBSwiftValue.bool(dictionary["needPassword"])
        dataModel.connectable = MKWBSwiftValue.bool(dictionary["connectable"])
        dataModel.txPower = MKWBSwiftValue.int(dictionary["txPower"])
        return dataModel
    }
}
