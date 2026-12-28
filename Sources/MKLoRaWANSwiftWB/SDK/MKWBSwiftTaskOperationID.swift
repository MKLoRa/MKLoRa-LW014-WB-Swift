//
//  MKWBSwiftTaskOperationID.swift
//  MKLoRaWANSwiftWB
//

import Foundation

/// 通信任务 ID（对应 OC `mk_wb_taskOperationID`）
public enum MKWBSwiftTaskOperationID: Int, Sendable {
    case `default` = 0

    // MARK: - Read
    case readDeviceModel // 读取产品型号
    case readFirmware // 读取固件版本
    case readHardware // 读取硬件类型
    case readSoftware // 读取软件版本
    case readManufacturer // 读取厂商信息
    case readDeviceType // 读取产品类型

    // MARK: - 系统参数读取
    case readMacAddress // 读取mac地址
    case readMotorState // 读取马达异常状态
    case readTimeZone // 读取时区
    case readHeartbeatInterval // 读取设备心跳间隔
    case readIndicatorSettings // 读取指示灯开关状态
    case readHallPowerOffStatus // 读取霍尔关机功能
    case readShutdownPayloadStatus // 读取关机信息上报状态
    case readThreeAxisWakeupConditions // 读取三轴唤醒条件
    case readThreeAxisMotionParameters // 读取运动检测判断条件
    case readVibrationIntensity // 读取马达震动强度
    case readBatteryVoltage // 读取电池电量
    case readPCBAStatus // 读取产测状态
    case readSelftestStatus // 读取自检故障原因
    case readTemperature // 读取温度
    case readLightIlluminationIntensity // 读取光照

    // MARK: - 电池管理参数
    case readAllCycleBatteryInformation // 读取所有周期电池电量消耗
    case readLowPowerPrompt // 读取低电百分比
    case readLowPowerPayloadStatus // 读取低电触发心跳开关状态
    case readLowPowerPayloadInterval // 读取低电状态下低电信息包上报间隔
    case readAutoPowerOnAfterCharging // 读取充电自动开机功能

    // MARK: - 蓝牙参数读取
    case readConnectationNeedPassword // 读取连接是否需要密码
    case readPassword // 读取连接密码
    case readBroadcastTimeout // 读取蓝牙广播超时时间
    case readBeaconStatus // 读取Beacon模式开关
    case readAdvInterval // 读取广播间隔
    case readTxPower // 读取蓝牙TX Power
    case readDeviceName // 读取广播名称

    // MARK: - 模式相关参数读取
    case readWorkMode // 读取工作模式
    case readStandbyModePositioningStrategy // 读取待机模式定位策略
    case readPeriodicModePositioningStrategy // 读取定期模式定位策略
    case readPeriodicModeReportInterval // 读取定期模式上报间隔
    case readTimingModePositioningStrategy // 读取定时模式定位策略
    case readTimingModeReportingTimePoint // 读取定时模式时间点
    case readMotionModeEventsNotifyEventOnStart // 读取运动模式-运动开始事件信息开关
    case readMotionModeEventsFixOnStart // 读取运动模式-运动开始定位开关
    case readMotionModePosStrategyOnStart // 读取运动开始定位策略
    case readMotionModeNumberOfFixOnStart // 读取运动开始定位上报次数
    case readMotionModeEventsNotifyEventInTrip // 读取运动模式-运动中事件信息开关
    case readMotionModeEventsFixInTrip // 读取运动模式-运动中定位开关
    case readMotionModePosStrategyInTrip // 读取运动中定位策略
    case readMotionModeReportIntervalInTrip // 读取运动中定位间隔
    case readMotionModeEventsNotifyEventOnEnd // 读取运动模式-运动结束事件信息开关
    case readMotionModeEventsFixOnEnd // 读取运动模式-运动结束定位开关
    case readMotionModePosStrategyOnEnd // 读取运动结束定位策略
    case readMotionModeReportIntervalOnEnd // 读取运动结束定位间隔
    case readMotionModeNumberOfFixOnEnd // 读取运动结束定位次数
    case readMotionModeTripEndTimeout // 读取运动结束判断时间
    case readMotionModeEventsFixOnStationaryState // 读取运动模式-静止定位开关
    case readPosStrategyOnStationary // 读取运动静止状态定位策略
    case readReportIntervalOnStationary // 读取运动禁止状态上报间隔
    case readTimeSegmentedModeStrategy // 读取定时+定期模式-定位策略
    case readTimeSegmentedModeTimePeriodSetting // 读取定时+定期模式-定时时间段

    // MARK: - 蓝牙扫描过滤参数读取
    case readRssiFilterValue // 读取RSSI过滤规则
    case readFilterRelationship // 读取广播内容过滤逻辑
    case readFilterTypeStatus // 读取过滤设备类型开关
    case readFilterByMacPreciseMatch // 读取精准过滤MAC开关
    case readFilterByMacReverseFilter // 读取反向过滤MAC开关
    case readFilterMACAddressList // 读取MAC过滤列表
    case readFilterByAdvNamePreciseMatch // 读取精准过滤ADV Name开关
    case readFilterByAdvNameReverseFilter // 读取反向过滤ADV Name开关
    case readFilterAdvNameList // 读取ADV Name过滤列表
    case readFilterByBeaconStatus // 读取iBeacon类型过滤开关
    case readFilterByBeaconMajorRange // 读取iBeacon类型Major范围
    case readFilterByBeaconMinorRange // 读取iBeacon类型Minor范围
    case readFilterByBeaconUUID // 读取iBeacon类型UUID
    case readFilterByUIDStatus // 读取UID类型过滤开关
    case readFilterByUIDNamespaceID // 读取UID类型过滤的Namespace ID
    case readFilterByUIDInstanceID // 读取UID类型过滤的Instance ID
    case readFilterByURLStatus // 读取URL类型过滤开关
    case readFilterByURLContent // 读取URL过滤的内容
    case readFilterByTLMStatus // 读取TLM过滤开关
    case readFilterByTLMVersion // 读取TLM过滤类型
    case readFilterByBXPBeaconStatus // 读取BXP-iBeacon类型过滤开关
    case readFilterByBXPBeaconMajorRange // 读取BXP-iBeacon类型Major范围
    case readFilterByBXPBeaconMinorRange // 读取BXP-iBeacon类型Minor范围
    case readFilterByBXPBeaconUUID // 读取BXP-iBeacon类型UUID
    case readBXPAccFilterStatus // 读取BeaconX Pro-ACC设备过滤开关
    case readBXPTHFilterStatus // 读取BeaconX Pro-T&H设备过滤开关
    case readBXPDeviceInfoFilterStatus // 读取BXP-DeviceInfo过滤条件开关
    case readBXPButtonFilterStatus // 读取BXP-Button过滤条件开关
    case readBXPButtonAlarmFilterStatus // 读取BXP-Button报警过滤开关
    case readFilterByBXPTagIDStatus // 读取BXP-T&S TagID类型开关
    case readPreciseMatchTagIDStatus // 读取BXP-T&S TagID类型精准过滤tagID开关
    case readReverseFilterTagIDStatus // 读取读取BXP-T&S TagID类型反向过滤tagID开关
    case readFilterBXPTagIDList // 读取BXP-T&S TagID过滤规则
    case readFilterBXPTofStatus // 读取BXP-TOF设备过滤开关
    case readFilterBXPTofMfgCodeList // 读取BXP-TOF设备过滤MFG code
    case readFilterByPirStatus // 读取PIR过滤开关
    case readFilterByPirDetectionStatus // 读取PIR设备过滤sensor_detection_status
    case readFilterByPirSensorSensitivity // 读取PIR设备过滤sensor_sensitivity
    case readFilterByPirDoorStatus // 读取PIR设备过滤door_status
    case readFilterByPirDelayResponseStatus // 读取PIR设备过滤delay_response_status
    case readFilterByPirMajorRange // 读取PIR设备Major过滤范围
    case readFilterByPirMinorRange // 读取PIR设备Minor过滤范围
    case readFilterByNanoBeaconStatus // 读取NanoBeaconInfo类型过滤开关
    case readFilterByNanoBeaconAdvType // 读取NanoBeaconInfo类型过滤ADV TYPE
    case readFilterByNanoBeaconTriggerStatus // 读取NanoBeaconInfo类型过滤Trigger Status
    case readFilterByOtherStatus // 读取Other过滤条件开关
    case readFilterByOtherRelationship // 读取Other过滤条件的逻辑关系
    case readFilterByOtherConditions // 读取Other的过滤条件列表

    // MARK: - 定位参数读取
    case readGpsLimitUploadStatus // 读取GPS极限上传开关
    case readOutdoorBLEReportInterval // 读取室外蓝牙定位上报间隔
    case readOutdoorGPSReportInterval // 读取室外GPS定位上报间隔
    case readBluetoothFixMechanism // 读取蓝牙定位机制
    case readBlePositioningTimeout // 读取蓝牙定位超时时间
    case readBlePositioningNumberOfMac // 读取蓝牙定位成功MAC数量
    case readBeaconVoltageReportInBleFix // 读取蓝牙beacon电压上报开关
    case readBleFailureDateReport // 读取在BLE+GPS策略下上报BLE定位失败数据开关
    case readGPSFixPositioningTimeout // 读取GPS定位超时时间
    case readGPSFixPDOP // 读取GPS定位PDOP
    case readGPSFixExtraPositioningDuration // 读取L76K_GPS首次定位额外超时时间
    case readGPSGNSSStatelliteDataReportStatus // 读取L76K_GPS定位成功时上报卫星信号强度开关

    // MARK: - 设备控制参数配置
    case powerOff // 关机
    case restartDevice // 配置设备重新入网
    case factoryReset // 设备恢复出厂设置
    case motorStateReset // 马达异常状态清除
    case configDeviceTime // 配置时间戳
    case configTimeZone // 配置时区
    case configHeartbeatInterval // 配置设备心跳间隔
    case configIndicatorSettings // 配置指示灯开关状态
    case configHallPowerOffStatus // 配置霍尔关机功能
    case configShutdownPayloadStatus // 配置关机信息上报状态
    case configThreeAxisWakeupConditions // 配置三轴唤醒条件
    case configThreeAxisMotionParameters // 配置运动检测判断
    case configVibrationIntensityType // 配置马达震动强度

    // MARK: - 电池参数
    case batteryReset // 清除电池电量数据
    case configLowPowerPrompt // 配置低电百分比
    case configLowPowerPayloadStatus // 配置低电触发心跳开关状态
    case configLowPowerPayloadInterval // 配置低电状态下低电信息包上报间隔
    case configAutoPowerOnAfterCharging // 配置充电自动开机功能

    // MARK: - 蓝牙参数配置
    case configNeedPassword // 配置是否需要连接密码
    case configPassword // 配置连接密码
    case configBroadcastTimeout // 配置蓝牙广播超时时间
    case configBeaconStatus // 配置Beacon模式开关
    case configAdvInterval // 配置广播间隔
    case configTxPower // 配置蓝牙TX Power
    case configDeviceName // 配置蓝牙广播名称

    // MARK: - 配置模式相关参数
    case configWorkMode // 配置工作模式
    case configStandbyModePositioningStrategy // 配置待机模式定位策略
    case configPeriodicModePositioningStrategy // 配置定期模式定位策略
    case configPeriodicModeReportInterval // 配置定期模式上报间隔
    case configTimingModePositioningStrategy // 配置定时模式定位策略
    case configTimingModeReportingTimePoint // 配置定时模式时间点
    case configMotionModeEventsNotifyEventOnStart // 配置运动模式-运动开始事件信息开关
    case configMotionModeEventsFixOnStart // 配置运动模式-运动开始定位开关
    case configMotionModePosStrategyOnStart // 配置运动开始定位策略
    case configMotionModeNumberOfFixOnStart // 配置运动开始定位上报次数
    case configMotionModeEventsNotifyEventInTrip // 配置运动模式-运动中事件信息开关
    case configMotionModeEventsFixInTrip // 配置运动模式-运动中定位开关
    case configMotionModePosStrategyInTrip // 配置运动中定位策略
    case configMotionModeReportIntervalInTrip // 配置运动中定位间隔
    case configMotionModeEventsNotifyEventOnEnd // 配置运动模式-运动结束事件信息开关
    case configMotionModeEventsFixOnEnd // 配置运动模式-运动结束定位开关
    case configMotionModePosStrategyOnEnd // 配置运动结束定位策略
    case configMotionModeReportIntervalOnEnd // 配置运动结束定位间隔
    case configMotionModeNumberOfFixOnEnd // 配置运动结束定位次数
    case configMotionModeTripEndTimeout // 配置运动结束判断时间
    case configMotionModeEventsFixOnStationaryState // 配置运动模式-静止定位开关
    case configPosStrategyOnStationary // 配置运动静止状态定位策略
    case configReportIntervalOnStationary // 配置运动禁止状态上报间隔
    case configTimeSegmentedModeStrategy // 配置定时+定期模式-定位策略
    case configTimeSegmentedModeTimePeriodSetting // 配置定时+定期模式-定时时间段

    // MARK: - 蓝牙扫描过滤参数配置
    case configRssiFilterValue // 配置rssi过滤规则
    case configFilterRelationship // 配置广播内容过滤逻辑
    case configFilterByMacPreciseMatch // 配置精准过滤MAC开关
    case configFilterByMacReverseFilter // 配置反向过滤MAC开关
    case configFilterMACAddressList // 配置MAC过滤规则
    case configFilterByAdvNamePreciseMatch // 配置精准过滤Adv Name开关
    case configFilterByAdvNameReverseFilter // 配置反向过滤Adv Name开关
    case configFilterAdvNameList // 配置Adv Name过滤规则
    case configFilterByBeaconStatus // 配置iBeacon类型过滤开关
    case configFilterByBeaconMajor // 配置iBeacon类型过滤的Major范围
    case configFilterByBeaconMinor // 配置iBeacon类型过滤的Minor范围
    case configFilterByBeaconUUID // 配置iBeacon类型过滤的UUID
    case configFilterByUIDStatus // 配置UID类型过滤的开关状态
    case configFilterByUIDNamespaceID // 配置UID类型过滤的Namespace ID
    case configFilterByUIDInstanceID // 配置UID类型过滤的Instance ID
    case configFilterByURLStatus // 配置URL类型过滤的开关状态
    case configFilterByURLContent // 配置URL类型过滤的内容
    case configFilterByTLMStatus // 配置TLM过滤开关
    case configFilterByTLMVersion // 配置TLM过滤数据类型
    case configFilterByBXPBeaconStatus // 配置BXP-iBeacon类型过滤开关
    case configFilterByBXPBeaconMajor // 配置BXP-iBeacon类型过滤的Major范围
    case configFilterByBXPBeaconMinor // 配置BXP-iBeacon类型过滤的Minor范围
    case configFilterByBXPBeaconUUID // 配置BXP-iBeacon类型过滤的UUID
    case configBXPAccFilterStatus // 配置BeaconX Pro-ACC设备过滤开关
    case configBXPTHFilterStatus // 配置BeaconX Pro-TH设备过滤开关
    case configFilterByBXPDeviceInfoStatus // 配置BXP-DeviceInfo过滤开关
    case configFilterByBXPButtonStatus // 配置BXP-Button过滤开关
    case configFilterByBXPButtonAlarmStatus // 配置BXP-Button类型过滤内容
    case configFilterByBXPTagIDStatus // 配置BXP-T&S TagID类型过滤开关
    case configPreciseMatchTagIDStatus // 配置BXP-T&S TagID类型精准过滤Tag-ID开关
    case configReverseFilterTagIDStatus // 配置BXP-T&S TagID类型反向过滤Tag-ID开关
    case configFilterBXPTagIDList // 配置BXP-T&S TagID过滤规则
    case configFilterByTofStatus // 配置BXP-TOF设备过滤开关
    case configFilterBXPTofList // 配置BXP-TOF设备过滤开关
    case configFilterByPirStatus // 配置PIR设备过滤开关
    case configFilterByPirDetectionStatus // 配置PIR设备过滤sensor_detection_status
    case configFilterByPirSensorSensitivity // 配置PIR设备过滤sensor_sensitivity
    case configFilterByPirDoorStatus // 配置PIR设备过滤door_status
    case configFilterByPirDelayResponseStatus // 配置PIR设备过滤delay_response_status
    case configFilterByPirMajor // 配置PIR设备Major过滤范围
    case configFilterByPirMinor // 配置PIR设备Minor过滤范围
    case configFilterByNanoBeaconStatus // 配置NanoBeaconInfo类型过滤开关
    case configFilterByNanoBeaconAdvType // 配置NanoBeaconInfo类型过滤ADV TYPE
    case configFilterByNanoBeaconTriggerStatus // 配置NanoBeaconInfo类型过滤Trigger Status
    case configFilterByOtherStatus // 配置Other过滤关系开关
    case configFilterByOtherRelationship // 配置Other过滤条件逻辑关系
    case configFilterByOtherConditions // 配置Other过滤条件列表

    // MARK: - 密码特征
    case connectPassword // 连接设备时候发送密码

    // MARK: - 设备LoRa参数读取
    case readLorawanNetworkStatus // 读取LoRaWAN网络状态
    case readLorawanRegion // 读取LoRaWAN频段
    case readLorawanModem // 读取LoRaWAN入网类型
    case readLorawanDEVEUI // 读取LoRaWAN DEVEUI
    case readLorawanAPPEUI // 读取LoRaWAN APPEUI
    case readLorawanAPPKEY // 读取LoRaWAN APPKEY
    case readLorawanDEVADDR // 读取LoRaWAN DEVADDR
    case readLorawanAPPSKEY // 读取LoRaWAN APPSKEY
    case readLorawanNWKSKEY // 读取LoRaWAN NWKSKEY
    case readLorawanADRACKLimit // 读取ADR_ACK_LIMIT
    case readLorawanADRACKDelay // 读取ADR_ACK_DELAY
    case readLorawanCH // 读取LoRaWAN CH
    case readLorawanDR // 读取LoRaWAN DR
    case readLorawanUplinkStrategy // 读取LoRaWAN数据发送策略
    case readLorawanDutyCycleStatus // 读取dutycyle
    case readLorawanDevTimeSyncInterval // 读取同步时间同步间隔
    case readLorawanNetworkCheckInterval // 读取网络确认间隔
    case readDeviceInfoPayloadData // 读取设备信息包上行配置
    case readHeartbeatPayloadData // 读取心跳包上行配置
    case readLowPowerPayloadData // 读取低电包上行配置
    case readEventPayloadData // 读取事件信息包上行配置
    case readPositioningPayloadData // 读取定位包上行配置
    case readGPSLimitPayloadData // 读取GPS极限定位包上行配置

    // MARK: - 辅助功能读取
    case readDownlinkPositioningStrategy // 读取下行请求定位策略
    case readManDownDetection // 读取闲置功能使能
    case readManDownDetectionTimeout // 读取Man Down检测超时时间
    case readManDownDetectionStrategy // 读取Man Down定位策略
    case readManDownDetectionReportInterval // 读取Man Down的定位数据上报间隔
    case readNotifyEventOnManDownStart // 读取ManDown开始事件开关
    case readNotifyEventOnManDownEnd // 读取ManDown结束事件开关
    case readAlarm1TriggerMode // 读取Alarm1触发方式
    case readAlarm1ExitTime // 读取Alarm1退出需要长按时间
    case readAlarm1PositioningStrategy // 读取Alarm1定位策略
    case readAlarm1ReportInterval // 读取Alarm1定位上报间隔
    case readAlarm1EventStart // 读取Alarm1开始事件通知
    case readAlarm1EventEnd // 读取Alarm1结束事件通知
    case readAlarm1ReportingDataLogic // 读取Alarm1自动退出方式
    case readAlarm1ExitByReportMaxCount // 读取事件类型1按次数退出状态下定位次数
    case readAlarm1ExitByReportInterval // 读取事件类型1按次数退出状态下上报间隔
    case readAlarm1ExitByAlarmMaxDuration // 读取事件类型1按超时时间退出状态下时长
    case readAlarm1ExitByAlarmReportInterval // 读取事件类型1按超时时间退出状态下上报间隔
    case readAlarm2TriggerMode // 读取Alarm2触发方式
    case readAlarm2ExitTime // 读取Alarm2退出需要长按时间
    case readAlarm2PositioningStrategy // 读取Alarm2定位策略
    case readAlarm2ReportInterval // 读取Alarm2定位上报间隔
    case readAlarm2EventStart // 读取Alarm2开始事件通知
    case readAlarm2EventEnd // 读取Alarm2结束事件通知
    case readAlarm2ReportingDataLogic // 读取Alarm2自动退出方式
    case readAlarm2ExitByReportMaxCount // 读取事件类型2按次数退出状态下定位次数
    case readAlarm2ExitByReportInterval // 读取事件类型2按次数退出状态下上报间隔
    case readAlarm2ExitByAlarmMaxDuration // 读取事件类型2按超时时间退出状态下时长
    case readAlarm2ExitByAlarmReportInterval // 读取事件类型2按超时时间退出状态下上报间隔

    // MARK: - 设备LoRa参数配置
    case configRegion // 配置LoRaWAN的region
    case configModem // 配置LoRaWAN的入网类型
    case configDEVEUI // 配置LoRaWAN的devEUI
    case configAPPEUI // 配置LoRaWAN的appEUI
    case configAPPKEY // 配置LoRaWAN的appKey
    case configDEVADDR // 配置LoRaWAN的DevAddr
    case configAPPSKEY // 配置LoRaWAN的APPSKEY
    case configNWKSKEY // 配置LoRaWAN的NwkSKey
    case configLorawanADRACKLimit // 配置ADR_ACK_LIMIT
    case configLorawanADRACKDelay // 配置ADR_ACK_DELAY
    case configCHValue // 配置LoRaWAN的CH值
    case configDRValue // 配置LoRaWAN的DR值
    case configUplinkStrategy // 配置LoRaWAN数据发送策略
    case configDutyCycleStatus // 配置LoRaWAN的duty cycle
    case configTimeSyncInterval // 配置LoRaWAN的同步指令间隔
    case configNetworkCheckInterval // 配置LoRaWAN的LinkCheckReq间隔
    case configDeviceInfoPayload // 配置设备信息包上行配置
    case configHeartbeatPayload // 配置心跳包上行配置
    case configLowPowerPayload // 配置低电包上行配置
    case configEventPayloadWithMessageType // 配置事件信息包上行配置
    case configPositioningPayload // 配置定位包上行配置
    case configGPSLimitPayload // 配置GPS极限定位包上行配置

    // MARK: - 辅助功能配置
    case configDownlinkPositioningStrategyy // 配置下行请求定位策略
    case configManDownDetectionStatus // 配置闲置功能使能
    case configManDownDetectionTimeout // 配置Man Down检测超时时间
    case configManDownPositioningStrategyy // 配置Man Down定位策略
    case configManDownDetectionReportInterval // Man Down的定位数据上报间隔
    case configNotifyEventOnManDownStart // 配置ManDown开始事件开关
    case configNotifyEventOnManDownEnd // 配置ManDown结束事件开关
    case configAlarm1TriggerMode // 配置Alarm1触发方式
    case configAlarm1ExitTime // 配置Alarm1退出长按时间
    case configAlarm1PositioningStrategy // 配置Alarm1定位策略
    case configAlarm1ReportInterval // 配置Alarm1定位上报间隔
    case configAlarm1EventStart // 配置Alarm1开始事件通知
    case configAlarm1EventEnd // 配置Alarm1结束事件通知
    case configAlarm1ReportingDataLogic // 配置Alarm1自动退出方式
    case configAlarm1ExitByReportMaxCount // 配置事件类型1按次数退出状态下定位次数
    case configAlarm1ExitByReportInterval // 配置事件类型1按次数退出状态下上报间隔
    case configAlarm1ExitByAlarmMaxDuration // 配置事件类型1按超时时间退出状态下时长
    case configAlarm1ExitByAlarmReportInterval // 配置事件类型1按超时时间退出状态下上报间隔
    case configAlarm2TriggerMode // 配置Alarm2触发方式
    case configAlarm2ExitTime // 配置Alarm2退出长按时间
    case configAlarm2PositioningStrategy // 配置Alarm2定位策略
    case configAlarm2ReportInterval // 配置Alarm2定位上报间隔
    case configAlarm2EventStart // 配置Alarm2开始事件通知
    case configAlarm2EventEnd // 配置Alarm2结束事件通知
    case configAlarm2ReportingDataLogic // 配置Alarm2自动退出方式
    case configAlarm2ExitByReportMaxCount // 配置事件类型2按次数退出状态下定位次数
    case configAlarm2ExitByReportInterval // 配置事件类型2按次数退出状态下上报间隔
    case configAlarm2ExitByAlarmMaxDuration // 配置事件类型2按超时时间退出状态下时长
    case configAlarm2ExitByAlarmReportInterval // 配置事件类型2按超时时间退出状态下上报间隔

    // MARK: - 定位参数配置
    case configGpsLimitUploadStatus // 配置GPS极限上传开关
    case configOutdoorBLEReportInterval // 配置室外蓝牙定位上报间隔
    case configOutdoorGPSReportInterval // 配置室外GPS定位上报间隔
    case configBluetoothFixMechanism // 配置蓝牙定位机制
    case configBlePositioningTimeout // 配置蓝牙定位超时时间
    case configBlePositioningNumberOfMac // 配置蓝牙定位mac数量
    case configBeaconVoltageReportInBleFixStatus // 配置蓝牙beacon电压上报开关
    case configBleFailureDateReport // 配置在BLE+GPS策略下上报BLE定位失败数据开关
    case configGPSFixPositioningTimeout // 配置GPS定位超时时间
    case configGPSFixPDOP // 配置GPS定位PDOP
    case configGPSFixExtraPositioningDuration // 配置L76K_GPS首次定位额外超时时间
    case configGPSGNSSStatelliteDataReportStatus // 配置L76K_GPS定位成功时上报卫星信号强度开关
}
