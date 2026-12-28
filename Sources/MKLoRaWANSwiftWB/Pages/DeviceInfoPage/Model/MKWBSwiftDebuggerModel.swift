//
//  MKWBSwiftDebuggerModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKLoRaSwiftCommonModule

/// Debugger 页数据模型（对应 OC `MKWBDebuggerModel`）
public class MKWBSwiftDebuggerModel: NSObject, MKLoRaSwiftDebuggerPageProtocol {

    /// 设备mac地址，由控制器赋值
    public var macAddress = ""

    private var logBlock: ((String) -> Void)?

    private let databaseName = "MKWBLogDB"

    private let tableName = "MKWBLogDataTable"

    // MARK: - MKLoRaSwiftDebuggerPageProtocol

    /// 设备连接状态，由 CentralManager 实时提供
    public var isDeviceConnected: Bool {
        MKWBSwiftCentralManager.shared.connectStatus == .connected
    }

    public func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void,
                             failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.readLocalLogs(macAddress: macAddress,
                                                    databaseName: databaseName,
                                                    tableName: tableName,
                                                    sucBlock: { logList in
                                                        sucBlock(logList.map { $0 as [String: Any] })
                                                    },
                                                    failedBlock: failedBlock)
    }

    public func deleteAllLogs(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.deleteDatas(macAddress: macAddress,
                                                  databaseName: databaseName,
                                                  tableName: tableName,
                                                  sucBlock: sucBlock,
                                                  failedBlock: failedBlock)
    }

    public func insertLogDatas(_ logList: [[String: Any]],
                               macAddress: String,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.insertLogDatas(logList,
                                                     macAddress: macAddress,
                                                     databaseName: databaseName,
                                                     tableName: tableName,
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    public func startDebuggerMode(logBlock: @escaping (String) -> Void) {
        self.logBlock = logBlock
        MKWBSwiftCentralManager.shared.logDelegate = self
        _ = MKWBSwiftCentralManager.shared.notifyLogData(true)
    }

    public func stopDebuggerMode() {
        logBlock = nil
        _ = MKWBSwiftCentralManager.shared.notifyLogData(false)
    }

    // MARK: - MKLoRaSwiftDebuggerPageProtocol optional

    public func debuggerModeStartNotificationName() -> String? {
        Notification.Name.mk_wb_startDebuggerMode.rawValue
    }

    public func debuggerModeStopNotificationName() -> String? {
        Notification.Name.mk_wb_stopDebuggerMode.rawValue
    }

    public func popToRootViewControllerNotificationName() -> String? {
        Notification.Name.mk_wb_popToRootViewControllerNotification.rawValue
    }

    public func peripheralConnectStateChangedNotificationName() -> String? {
        Notification.Name.mk_wb_peripheralConnectStateChangedNotification.rawValue
    }
}

// MARK: - MKWBSwiftCentralManagerLogDelegate
extension MKWBSwiftDebuggerModel: MKWBSwiftCentralManagerLogDelegate {

    public func mk_wb_receiveLog(_ deviceLog: String) {
        guard let logBlock = logBlock, !deviceLog.isEmpty else { return }
        logBlock(deviceLog)
    }
}
