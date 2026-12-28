//
//  MKWBSwiftUpdateModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKLoRaSwiftCommonModule

/// DFU 升级页数据模型（对应 OC `MKWBUpdateModel`）
public class MKWBSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKWBSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        Notification.Name.mk_wb_startDfuProcessNotification.rawValue
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKWBSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKWBSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_wb_centralDeallocNotification, object: nil)
    }
}
