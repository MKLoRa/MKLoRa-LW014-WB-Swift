//
//  MKWBSwiftValue.swift
//  MKLoRaWANSwiftWB
//

import Foundation

/// SDK 回调里的 result 字段可能来自不同固件（NSNumber / String），
/// 这里统一做兼容取值，避免直接使用 `as? Int` 丢弃 NSNumber 数据。
enum MKWBSwiftValue {

    static func int(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let string = value as? String {
            return Int(string) ?? 0
        }
        return 0
    }

    static func bool(_ value: Any?) -> Bool {
        if let number = value as? NSNumber {
            return number.boolValue
        }
        if let string = value as? String {
            return string == "1" || string.lowercased() == "true"
        }
        return false
    }

    static func string(_ value: Any?) -> String {
        if let number = value as? NSNumber {
            return number.stringValue
        }
        if let string = value as? String {
            return ["(null)", "null", "<null>"].contains(string) ? "" : string
        }
        return ""
    }
}
