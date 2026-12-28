//
//  MKWBSwiftModuleRouter.swift
//  MKLoRaWANSwiftWB
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANWB_Module`）
@MainActor
public enum MKWBSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKWBSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKWBSwiftAboutModel()
        return vc
    }
}
