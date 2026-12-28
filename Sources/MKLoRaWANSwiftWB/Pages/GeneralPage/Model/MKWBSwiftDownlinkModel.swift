//
//  MKWBSwiftDownlinkModel.swift
//  MKLoRaWANSwiftWB
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Downlink For Position 页数据模型（对应 OC `MKWBDownlinkModel`）
public class MKWBSwiftDownlinkModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    /// Positioning Strategy
    public var positioningStrategy: Int = 0

    // MARK: - MKLoRaSwiftDownlinkPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKWBSwiftInterface.wb_readDownlinkPositioningStrategy(sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.positioningStrategy = MKWBSwiftValue.int(result?["strategy"])
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKWBSwiftInterface.wb_configDownlinkPositioningStrategy(MKWBSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .ble,
                                                               sucBlock: {
                                                                   sucBlock()
                                                               }, failedBlock: { error in
                                                                   failedBlock(error as NSError)
                                                               })
    }
}
