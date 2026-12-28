//
//  MKWBSwiftSDKDataAdopter.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKSwiftBleModule

/// 协议数据转换（对应 OC `MKWBSDKDataAdopter`）
public enum MKWBSwiftSDKDataAdopter {

    public static func lorawanRegionString(_ region: MKWBSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923: return "00"
        case .au915: return "01"
        case .eu868: return "05"
        case .kr920: return "06"
        case .in865: return "07"
        case .us915: return "08"
        case .ru864: return "09"
        case .as923_1: return "0a"
        case .as923_2: return "0b"
        case .as923_3: return "0c"
        case .as923_4: return "0d"
        }
    }

    public static func fetchTxPower(_ txPower: MKWBSwiftTxPower) -> String {
        switch txPower {
        case .four4dBm: return "04"
        case .three3dBm: return "03"
        case .zero0dBm: return "00"
        case .neg4dBm: return "fc"
        case .neg8dBm: return "f8"
        case .neg12dBm: return "f4"
        case .neg16dBm: return "f0"
        case .neg20dBm: return "ec"
        case .neg40dBm: return "d8"
        }
    }

    /// 实际值转换为 0dBm、4dBm 等
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "04": return "4dBm"
        case "03": return "3dBm"
        case "00": return "0dBm"
        case "fc": return "-4dBm"
        case "f8": return "-8dBm"
        case "f4": return "-12dBm"
        case "f0": return "-16dBm"
        case "ec": return "-20dBm"
        case "d8": return "-40dBm"
        default: return "0dBm"
        }
    }

    public static func fetchDataFormatString(_ dataType: MKWBSwiftDataFormat) -> String {
        switch dataType {
        case .das: return "00"
        case .customer: return "01"
        }
    }

    /// 过滤的 mac 列表
    public static func parseFilterMacList(_ content: String) -> [String] {
        guard !content.isEmpty, content.count >= 4 else { return [] }
        var index = 0
        var dataList: [String] = []
        for _ in 0..<content.count {
            if index >= content.count { break }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) { break }
            let subContent = content.bleSubstring(from: index, length: subLen * 2)
            index += subLen * 2
            dataList.append(subContent)
        }
        return dataList
    }

    /// 过滤的 Adv Name 列表（分帧数据拼接后解析）
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        guard !contentList.isEmpty else { return [] }
        var contentData = Data()
        for data in contentList {
            contentData.append(data)
        }
        guard !contentData.isEmpty else { return [] }
        var index = 0
        var advNameList: [String] = []
        for _ in 0..<contentData.count {
            if index >= contentData.count { break }
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(contentData.subdata(in: index..<(index + 1)))
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString, range: NSRange(location: 0, length: lenString.count))
            guard index + 1 + subLen <= contentData.count else { break }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            if let advName = String(data: subData, encoding: .utf8) {
                advNameList.append(advName)
            }
            index += (subLen + 1)
        }
        return advNameList
    }

    /// 过滤的 url（分帧数据拼接后解析）
    public static func parseFilterUrlContent(_ contentList: [Data]) -> String {
        guard !contentList.isEmpty else { return "" }
        var contentData = Data()
        for data in contentList {
            contentData.append(data)
        }
        guard !contentData.isEmpty else { return "" }
        return String(data: contentData, encoding: .utf8) ?? ""
    }

    /// 将协议中的数值对应到原型中去
    public static func parseOtherRelationship(_ other: String) -> String {
        guard !other.isEmpty else { return "0" }
        switch other {
        case "00": return "0"     // A
        case "01": return "1"     // A&B
        case "02": return "2"     // A|B
        case "03": return "3"     // A & B & C
        case "04": return "4"     // (A & B) | C
        case "05": return "5"     // A | B | C
        default: return "0"
        }
    }

    /// 解析 Other 当前过滤条件列表
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        guard !content.isEmpty, content.count >= 4 else { return [] }
        var index = 0
        var dataList: [[String: Any]] = []
        for _ in 0..<content.count {
            if index >= content.count { break }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) { break }
            let subContent = content.bleSubstring(from: index, length: subLen * 2)
            guard subContent.count >= 6 else { break }
            let type = subContent.bleSubstring(from: 0, length: 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent, range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent, range: NSRange(location: 4, length: 2))
            let data = subContent.bleSubstring(from: 6, length: subContent.count - 6)
            dataList.append([
                "type": type,
                "start": start,
                "end": end,
                "data": data,
            ])
            index += subLen * 2
        }
        return dataList
    }

    public static func parseOtherRelationshipToCmd(_ relationship: MKWBSwiftFilterByOther) -> String {
        switch relationship {
        case .a: return "00"
        case .ab: return "01"
        case .aOrB: return "02"
        case .abc: return "03"
        case .abOrC: return "04"
        case .aOrBOrC: return "05"
        }
    }

    public static func isConfirmRawFilterProtocol(_ params: MKWBSwiftBLEFilterRawDataProtocol) -> Bool {
        if params.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            params.dataType = "00"
        }
        if params.dataType == "00" {
            params.minIndex = 0
            params.maxIndex = 0
        }
        guard params.dataType.count == 2,
              MKSwiftBleSDKAdopter.checkHexCharacter(params.dataType) else {
            return false
        }
        if params.minIndex == 0 && params.maxIndex == 0 {
            guard !params.rawData.isEmpty,
                  params.rawData.count <= 58,
                  MKSwiftBleSDKAdopter.checkHexCharacter(params.rawData),
                  params.rawData.count % 2 == 0 else {
                return false
            }
            return true
        }
        if params.minIndex < 0 || params.minIndex > 29 || params.maxIndex < 0 || params.maxIndex > 29 {
            return false
        }
        if params.minIndex == 0 && params.maxIndex != 0 {
            return false
        }
        if params.maxIndex < params.minIndex {
            return false
        }
        guard !params.rawData.isEmpty,
              params.rawData.count <= 58,
              MKSwiftBleSDKAdopter.checkHexCharacter(params.rawData) else {
            return false
        }
        let totalLen = (params.maxIndex - params.minIndex + 1) * 2
        if params.rawData.count != totalLen {
            return false
        }
        return true
    }

    public static func fetchDeviceModeValue(_ deviceMode: MKWBSwiftDeviceMode) -> String {
        switch deviceMode {
        case .standbyMode: return "00"
        case .periodicMode: return "01"
        case .timingMode: return "02"
        case .motionMode: return "03"
        case .timeSegmentedMode: return "04"
        }
    }

    public static func fetchPositioningStrategyCommand(_ strategy: MKWBSwiftPositioningStrategy) -> String {
        switch strategy {
        case .ble: return "00"
        case .gps: return "01"
        case .bleAndGps_1: return "02"
        case .bleAndGps_2: return "03"
        case .bleAndGps_3: return "04"
        }
    }

    /// 定时模式上报时间点指令内容
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKWBSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 { return "" }
        guard !dataList.isEmpty else { return "00" }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(2 * dataList.count), byteLen: 1)
        var resultString = len
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 3 {
                return ""
            }
            let timeValue = (data.hour == 0 && data.minuteGear == 0)
                ? 1440
                : (60 * data.hour + 15 * data.minuteGear)
            let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 2)
            resultString += timeString
        }
        return resultString
    }

    /// 定时+定期模式时间段指令内容
    public static func fetchimeSegmentedModeTimePeriodSetting(_ dataList: [MKWBSwiftTimeSegmentedModeTimePeriodSettingProtocol]) -> String {
        if dataList.count > 3 { return "" }
        guard !dataList.isEmpty else { return "00" }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(8 * dataList.count), byteLen: 1)
        var resultString = len

        for (index, data) in dataList.enumerated() {
            if data.startHour < 0 || data.startHour > 24 || data.startMinuteGear < 0 || data.startMinuteGear > 59 {
                return ""
            }
            if data.endHour < 0 || data.endHour > 24 || data.endMinuteGear < 0 || data.endMinuteGear > 59 {
                return ""
            }
            if data.interval < 30 || data.interval > 86400 {
                return ""
            }
            var startTimeValue = 0
            if data.startHour == 0 && data.startMinuteGear == 0 {
                startTimeValue = 0
            } else if data.startHour == 24 && data.startMinuteGear == 0 {
                startTimeValue = 1440
            } else {
                startTimeValue = 60 * data.startHour + data.startMinuteGear
            }
            var endTimeValue = 0
            if data.endHour == 0 && data.endMinuteGear == 0 {
                endTimeValue = 0
            } else if data.endHour == 24 && data.endMinuteGear == 0 {
                endTimeValue = 1440
            } else {
                endTimeValue = 60 * data.endHour + data.endMinuteGear
            }
            if startTimeValue > endTimeValue {
                return ""
            }
            if index > 0 {
                let previousData = dataList[index - 1]
                var preEndTimeValue = 0
                if previousData.endHour == 0 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 0
                } else if previousData.endHour == 24 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 1440
                } else {
                    preEndTimeValue = 60 * previousData.endHour + previousData.endMinuteGear
                }
                if startTimeValue < preEndTimeValue {
                    return ""
                }
            }
            let startTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(startTimeValue), byteLen: 2)
            let endTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(endTimeValue), byteLen: 2)
            let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(data.interval), byteLen: 4)
            resultString += (startTimeString + endTimeString + intervalString)
        }
        return resultString
    }

    /// 解析定时模式上报时间点
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        guard !content.isEmpty, content.count >= 4 else { return [] }
        if content == "00" { return [] }
        let totalByte = content.count / 4
        var tempList: [[String: Any]] = []
        for i in 0..<totalByte {
            let tempString = content.bleSubstring(from: i * 4, length: 4)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString, range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 1440 {
                // minuteGear:0(00分) 1(15分) 2(30分) 3(45分)
                hour = tempValue / 60
                minuteGear = (tempValue % 60) / 15
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }
        return tempList
    }

    /// 解析定时+定期模式时间段
    public static func parseTimeSegmentedModeTimePeriodSetting(_ content: String) -> [[String: Any]] {
        guard !content.isEmpty, content.count >= 16 else { return [] }
        if content == "00" { return [] }
        let totalByte = content.count / 16
        var tempList: [[String: Any]] = []
        for i in 0..<totalByte {
            let tempString = content.bleSubstring(from: i * 16, length: 16)

            let startTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString, range: NSRange(location: 0, length: 4))
            var startHour = 0
            var startMinuteGear = 0
            if startTempValue < 1440 {
                startHour = startTempValue / 60
                startMinuteGear = startTempValue % 60
            } else if startTempValue == 1440 {
                startHour = 24
                startMinuteGear = 0
            }

            let endTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString, range: NSRange(location: 4, length: 4))
            var endHour = 0
            var endMinuteGear = 0
            if endTempValue < 1440 {
                endHour = endTempValue / 60
                endMinuteGear = endTempValue % 60
            } else if endTempValue == 1440 {
                endHour = 24
                endMinuteGear = 0
            }

            let interval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(tempString, range: NSRange(location: 8, length: 8))

            tempList.append([
                "startHour": startHour,
                "startMinuteGear": startMinuteGear,
                "endHour": endHour,
                "endMinuteGear": endMinuteGear,
                "reportInterval": interval,
            ])
        }
        return tempList
    }

    /// 解析指示灯开关状态
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        guard content.count >= 16 else { return [:] }
        var index = 0

        let lowPower = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let broadcast = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let networkCheck = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let inFix = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let fixSuccessful = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let failToFix = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let charging = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        let fullCharge = (content.bleSubstring(from: index, length: 2) == "01")
        index += 2

        var deviceState = false
        if content.count == 18 {
            // 支持 Device State
            deviceState = (content.bleSubstring(from: index, length: 2) == "01")
        }

        return [
            "charging": charging,
            "fullCharge": fullCharge,
            "lowPower": lowPower,
            "networkCheck": networkCheck,
            "inFix": inFix,
            "fixSuccessful": fixSuccessful,
            "failToFix": failToFix,
            "broadcast": broadcast,
            "deviceState": deviceState,
        ]
    }

    /// 指示灯开关状态指令内容
    public static func parseIndicatorSettingsCommand(_ params: MKWBSwiftIndicatorSettingsProtocol) -> String {
        let lowPower = (params.lowPower ? "01" : "00")
        let broadcast = (params.broadcast ? "01" : "00")
        let networkCheck = (params.networkCheck ? "01" : "00")
        let inFix = (params.inFix ? "01" : "00")
        let fixSuccessful = (params.fixSuccessful ? "01" : "00")
        let failToFix = (params.failToFix ? "01" : "00")
        let charging = (params.charging ? "01" : "00")
        let fullCharge = (params.fullCharge ? "01" : "00")

        if !params.supportDeviceState {
            return lowPower + broadcast + networkCheck + inFix + fixSuccessful + failToFix + charging + fullCharge
        }
        let deviceState = (params.deviceState ? "01" : "00")
        return lowPower + broadcast + networkCheck + inFix + fixSuccessful + failToFix + charging + fullCharge + deviceState
    }

    public static func fetchLRPositioningSystemString(_ system: MKWBSwiftPositioningSystem) -> String {
        switch system {
        case .gps: return "00"
        case .beidou: return "01"
        case .gpsAndBeidou: return "02"
        }
    }

    public static func fetchBluetoothFixMechanismString(_ priority: MKWBSwiftBluetoothFixMechanism) -> String {
        switch priority {
        case .timePriority: return "00"
        case .rssiPriority: return "01"
        }
    }
}
