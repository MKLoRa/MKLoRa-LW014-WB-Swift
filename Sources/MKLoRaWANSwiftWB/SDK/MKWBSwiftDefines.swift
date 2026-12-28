//
//  MKWBSwiftDefines.swift
//  MKLoRaWANSwiftWB
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_wb_peripheralConnectStateChangedNotification =
        Notification.Name("mk_wb_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_wb_centralManagerStateChangedNotification =
        Notification.Name("mk_wb_centralManagerStateChangedNotification")

    /// 引起设备断开连接的类型通知
    static let mk_wb_deviceDisconnectTypeNotification =
        Notification.Name("mk_wb_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_wb_centralConnectStatus`）
public enum MKWBSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_wb_centralManagerStatus`）
public enum MKWBSwiftCentralManagerStatus: Int, Sendable {
    case unable = 0
    case enable
}

/// 设备工作模式（对应 OC `mk_wb_deviceMode`）
public enum MKWBSwiftDeviceMode: Int, Sendable {
    /// Standby mode
    case standbyMode = 0
    /// Periodic mode
    case periodicMode
    /// Timing mode
    case timingMode
    /// Motion Mode
    case motionMode
    /// Time-Segmented Mode
    case timeSegmentedMode
}

/// 低电提示档位（对应 OC `mk_wb_lowPowerPrompt`）
public enum MKWBSwiftLowPowerPrompt: Int, Sendable {
    case tenPercent = 0
    case twentyPercent
    case thirtyPercent
    case fortyPercent
    case fiftyPercent
    case sixtyPercent
}

/// 马达震动强度（对应 OC `mk_wb_vibrationIntensityType`）
public enum MKWBSwiftVibrationIntensityType: Int, Sendable {
    case no = 0
    case low
    case medium
    case high
}

/// NanoBeacon 广播类型（对应 OC `mk_wb_nanoBeaconAdvType`）
public enum MKWBSwiftNanoBeaconAdvType: Int, Sendable {
    case all = 0
    case norma
    case trigger
}

/// NanoBeacon 触发状态（对应 OC `mk_wb_nanoBeaconTriggerStatus`）
public enum MKWBSwiftNanoBeaconTriggerStatus: Int, Sendable {
    case all = 0
    case no
    case cutOff
    case button
    case btnAndCutOff
}

/// 定位策略（对应 OC `mk_wb_positioningStrategy`）
public enum MKWBSwiftPositioningStrategy: Int, Sendable {
    /// BLE
    case ble = 0
    /// GPS
    case gps
    /// BLE + GPS
    case bleAndGps_1
    /// BLE * GPS
    case bleAndGps_2
    /// BLE & GPS
    case bleAndGps_3
}

/// 报警类型（对应 OC `mk_wb_alarmType`）
public enum MKWBSwiftAlarmType: Int, Sendable {
    case alarm1 = 0
    case alarm2
}

/// 报警数据上报逻辑（对应 OC `mk_wb_alarmReportingDataLogic`）
public enum MKWBSwiftAlarmReportingDataLogic: Int, Sendable {
    case continuousAlarm = 0
    case exitByReportCount
    case exitByAlarmDuration
}

/// 报警触发方式（对应 OC `mk_wb_alarmTriggerType`）
public enum MKWBSwiftAlarmTriggerType: Int, Sendable {
    case singleClick = 0
    case doubleClicks
    case tripleClicks
    case fourClicks
    case fiveClicks
    case sixClicks
    case sevenClicks
    case eightClicks
    case nineClicks
    case tenClicks
    case longPress1s
    case longPress2s
    case longPress3s
    case longPress4s
    case longPress5s
    case longPress6s
    case longPress7s
    case longPress8s
    case longPress9s
    case longPress10s
}

/// Alert 报警触发方式（对应 OC `mk_wb_alertAlarmTriggerMode`）
public enum MKWBSwiftAlertAlarmTriggerMode: Int, Sendable {
    case doubleClick = 0
    case tripleClick
    case longPressOneSecond
    case longPressTwoSeconds
    case longPressThreeSeconds
}

/// 两种蓝牙过滤规则之间的关系（对应 OC `mk_wb_filterRelationship`）
public enum MKWBSwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndadvNameAndRawData
    case advNameOrRawData
}

/// TLM 过滤类型（对应 OC `mk_wb_filterByTLMVersion`）
public enum MKWBSwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// Other 过滤条件关系（对应 OC `mk_wb_filterByOther`）
public enum MKWBSwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// 数据格式（对应 OC `mk_wb_dataFormat`）
public enum MKWBSwiftDataFormat: Int, Sendable {
    case das = 0
    case customer
}

/// 定位系统（对应 OC `mk_wb_positioningSystem`）
public enum MKWBSwiftPositioningSystem: Int, Sendable {
    case gps = 0
    case beidou
    case gpsAndBeidou
}

/// LoRaWAN 频段（对应 OC `mk_wb_loraWanRegion`）
public enum MKWBSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case eu868
    case kr920
    case in865
    case us915
    case ru864
    case as923_1
    case as923_2
    case as923_3
    case as923_4
}

/// LoRaWAN 入网方式（对应 OC `mk_wb_loraWanModem`）
public enum MKWBSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_wb_loraWanMessageType`）
public enum MKWBSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_wb_txPower`）
public enum MKWBSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
}

/// 蓝牙定位机制（对应 OC `mk_wb_bluetoothFixMechanism`）
public enum MKWBSwiftBluetoothFixMechanism: Int, Sendable {
    case timePriority = 0
    case rssiPriority
}

/// 运动检测状态（对应 OC `mk_wb_detectionStatus`）
public enum MKWBSwiftDetectionStatus: Int, Sendable {
    case noMotionDetected = 0
    case motionDetected
    case all
}

/// 传感器灵敏度（对应 OC `mk_wb_sensorSensitivity`）
public enum MKWBSwiftSensorSensitivity: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// 门状态（对应 OC `mk_wb_doorStatus`）
public enum MKWBSwiftDoorStatus: Int, Sendable {
    case close = 0
    case open
    case all
}

/// 延迟响应状态（对应 OC `mk_wb_delayResponseStatus`）
public enum MKWBSwiftDelayResponseStatus: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

// MARK: - 协议

/// 指示灯开关状态（对应 OC `mk_wb_indicatorSettingsProtocol`）
public protocol MKWBSwiftIndicatorSettingsProtocol: AnyObject {
    /// V1.0.7
    var supportDeviceState: Bool { get set }
    var lowPower: Bool { get set }
    var charging: Bool { get set }
    var fullCharge: Bool { get set }
    var broadcast: Bool { get set }
    var networkCheck: Bool { get set }
    var inFix: Bool { get set }
    var fixSuccessful: Bool { get set }
    var failToFix: Bool { get set }
    var deviceState: Bool { get set }
}

/// 定时模式上报时间点（对应 OC `mk_wb_timingModeReportingTimePointProtocol`）
public protocol MKWBSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 定时+定期模式时间段（对应 OC `mk_wb_timeSegmentedModeTimePeriodSettingProtocol`）
public protocol MKWBSwiftTimeSegmentedModeTimePeriodSettingProtocol: AnyObject {
    /// 0~24
    var startHour: Int { get set }
    /// 0-59
    var startMinuteGear: Int { get set }
    /// 0~24
    var endHour: Int { get set }
    /// 0-59
    var endMinuteGear: Int { get set }
    /// Report Interval   30s - 86400s
    var interval: Int { get set }
}

/// BLE 过滤原始数据（对应 OC `mk_wb_BLEFilterRawDataProtocol`）
public protocol MKWBSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the
    /// requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_wb_centralManagerScanDelegate`）
public protocol MKWBSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW014-WB",
    ///   "txPower": -55,                    // dBm
    ///   "deviceType": "00",
    ///   "voltage": "3.333",                // V
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "needPassword": false,
    ///   "lowPower": false,
    ///   "idle": false,
    ///   "workMode": "0",                   // 0 (Standby Mode), 1 (Periodic Mode), 2 (Timing Mode),
    ///                                      // 3 (Motion Mode), 4 (Time-Segmented Mode)
    ///   "deveui": "1122334455667788",
    ///   "connectable": true
    /// ]
    /// ```
    func mk_wb_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKWBSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_wb_startScan() {}

    /// 停止扫描
    func mk_wb_stopScan() {}
}

/// 日志代理（对应 OC `mk_wb_centralManagerLogDelegate`）
public protocol MKWBSwiftCentralManagerLogDelegate: AnyObject {
    func mk_wb_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKWBSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}

// MARK: - 分帧数据 key（对应 OC `mk_wb_totalNumKey` 等）

enum MKWBSwiftTaskKey {
    static let totalNum = "mk_wb_totalNumKey"
    static let totalIndex = "mk_wb_totalIndexKey"
    static let content = "mk_wb_contentKey"
}
