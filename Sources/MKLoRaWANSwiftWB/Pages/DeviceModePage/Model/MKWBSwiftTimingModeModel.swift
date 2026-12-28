//
//  MKWBSwiftTimingModeModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定时模式上报时间点模型（对应 OC `MKWBTimingModeTimePointModel`）
public typealias MKWBSwiftTimingModeTimePointModel = MKLoRaSwiftTimingModeTimePointModel

extension MKLoRaSwiftTimingModeTimePointModel: MKWBSwiftTimingModeReportingTimePointProtocol {}

/// Timing Mode 页数据模型（对应 OC `MKWBTimingModeModel`）
public class MKWBSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:BLE  1:GPS  2:BLE+GPS  3:BLE*GPS
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.readReportingTimePoint() {
                self.operationFailedBlock(with: "Read Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Reporting Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readTimingModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKWBSwiftPositioningStrategy(rawValue: self.strategy) ?? .ble
        MKWBSwiftInterface.wb_configTimingModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportingTimePoint() -> Bool {
        var success = false
        MKWBSwiftInterface.wb_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKWBSwiftTimingModeTimePointModel()
                pointModel.hour = MKWBSwiftValue.int(params["hour"])
                pointModel.minuteGear = MKWBSwiftValue.int(params["minuteGear"])
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var localList: [MKWBSwiftTimingModeReportingTimePointProtocol] = []
        for point in pointList {
            let localPoint = MKWBSwiftTimingModeTimePointModel()
            localPoint.hour = point.hour
            localPoint.minuteGear = point.minuteGear
            localList.append(localPoint)
        }
        var success = false
        MKWBSwiftInterface.wb_configTimingModeReportingTimePoint(localList, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKLoRaSwiftTimingModePageProtocol

    public var timePointMinuteGearList: [String]? {
        ["00", "15", "30", "45"]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
