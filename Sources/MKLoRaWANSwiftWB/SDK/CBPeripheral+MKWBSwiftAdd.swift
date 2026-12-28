//
//  CBPeripheral+MKWBSwiftAdd.swift
//  MKLoRaWANSwiftWB
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var wb_manufacturerKey: UInt8 = 0
private var wb_deviceModelKey: UInt8 = 0
private var wb_seriesNumberKey: UInt8 = 0
private var wb_hardwareKey: UInt8 = 0
private var wb_softwareKey: UInt8 = 0
private var wb_firmwareKey: UInt8 = 0

private var wb_passwordKey: UInt8 = 0
private var wb_disconnectTypeKey: UInt8 = 0
private var wb_customKey: UInt8 = 0
private var wb_logKey: UInt8 = 0

private var wb_passwordNotifySuccessKey: UInt8 = 0
private var wb_disconnectTypeNotifySuccessKey: UInt8 = 0
private var wb_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral 特征管理

public extension CBPeripheral {

    // MARK: - 特征读取

    /// 厂商信息（R）
    var wb_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号（R）
    var wb_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_deviceModelKey) as? CBCharacteristic
    }

    /// 序列号（R）
    var wb_seriesNumber: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_seriesNumberKey) as? CBCharacteristic
    }

    /// 硬件版本（R）
    var wb_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本（R）
    var wb_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_softwareKey) as? CBCharacteristic
    }

    /// 固件版本（R）
    var wb_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_firmwareKey) as? CBCharacteristic
    }

    /// 密码特征（W/N）
    var wb_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var wb_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var wb_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_customKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var wb_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &wb_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func wb_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &wb_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A25"):
                    objc_setAssociatedObject(self, &wb_seriesNumberKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &wb_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &wb_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &wb_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &wb_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &wb_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &wb_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &wb_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &wb_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func wb_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &wb_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &wb_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &wb_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func wb_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &wb_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &wb_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &wb_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess else {
            return false
        }
        guard wb_manufacturer != nil,
              wb_deviceModel != nil,
              wb_hardware != nil,
              wb_software != nil,
              wb_firmware != nil else {
            return false
        }
        guard wb_password != nil,
              wb_disconnectType != nil,
              wb_custom != nil,
              wb_log != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func wb_setNil() {
        objc_setAssociatedObject(self, &wb_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_seriesNumberKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &wb_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &wb_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &wb_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
