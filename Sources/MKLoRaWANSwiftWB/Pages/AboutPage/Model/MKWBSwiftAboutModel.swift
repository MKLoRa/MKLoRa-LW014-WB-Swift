//
//  MKWBSwiftAboutModel.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKWBAboutModel`）
public class MKWBSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW014-WB"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.2"
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKWBSwiftResource.icon(name: "wb_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKWBSwiftResource.icon(name: "wb_aboutBottomIcon")
    }
}
