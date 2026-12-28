//
//  MKWBSwiftIndicatorSettingsController.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Indicator Settings 页（对应 OC `MKWBIndicatorSettingsController`）
public class MKWBSwiftIndicatorSettingsController: MKSwiftBaseViewController {

    private lazy var dataModel: MKWBSwiftIndicatorSettingsModel = {
        let dataModel = MKWBSwiftIndicatorSettingsModel()
        dataModel.supportDeviceState = MKWBSwiftConnectModel.shared.isV107
        return dataModel
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()

        for _ in 0 ..< 5 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power"
        cellModel.isOn = dataModel.lowPower
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Bluetooth Broadcast"
        cellModel1.isOn = dataModel.broadcast
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Network Check"
        cellModel2.isOn = dataModel.networkCheck
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 3
        cellModel1.msg = "In Fix"
        cellModel1.isOn = dataModel.inFix
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 4
        cellModel2.msg = "Fix Successful"
        cellModel2.isOn = dataModel.fixSuccessful
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 5
        cellModel3.msg = "Fail To Fix"
        cellModel3.isOn = dataModel.failToFix
        section2List.append(cellModel3)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 6
        cellModel1.msg = "Charging"
        cellModel1.isOn = dataModel.charging
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 7
        cellModel2.msg = "Full Charge"
        cellModel2.isOn = dataModel.fullCharge
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 8
        cellModel.msg = "Device State"
        cellModel.isOn = dataModel.deviceState
        section4List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Indicator Settings"
        rightButton.setImage(MKWBSwiftResource.icon(name: "wb_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func list(for section: Int) -> [MKSwiftTextSwitchCellModel] {
        switch section {
        case 0: return section0List
        case 1: return section1List
        case 2: return section2List
        case 3: return section3List
        default: return section4List
        }
    }
}

// MARK: - UITableViewDelegate
extension MKWBSwiftIndicatorSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKWBSwiftIndicatorSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 4 {
            // Device State 仅 V1.0.7 及之后固件支持
            return (MKWBSwiftConnectModel.shared.isV107 ? section4List.count : 0)
        }
        return list(for: section).count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = list(for: indexPath.section)[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKWBSwiftIndicatorSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power
            dataModel.lowPower = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Bluetooth Broadcast
            dataModel.broadcast = isOn
            let cellModel = section1List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Network Check
            dataModel.networkCheck = isOn
            let cellModel = section1List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 3 {
            // In  Fix
            dataModel.inFix = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 4 {
            // Fix Successful
            dataModel.fixSuccessful = isOn
            let cellModel = section2List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 5 {
            // Fail To Fix
            dataModel.failToFix = isOn
            let cellModel = section2List[2]
            cellModel.isOn = isOn
            return
        }
        if index == 6 {
            // Charging
            dataModel.charging = isOn
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 7 {
            // Full Charge
            dataModel.fullCharge = isOn
            let cellModel = section3List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 8 {
            // Device State
            dataModel.deviceState = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            return
        }
    }
}
