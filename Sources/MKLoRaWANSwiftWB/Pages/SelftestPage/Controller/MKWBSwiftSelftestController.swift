//
//  MKWBSwiftSelftestController.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Selftest Interface 页（对应 OC `MKWBSelftestController`）
public class MKWBSwiftSelftestController: MKSwiftBaseViewController {

    private lazy var dataModel: MKWBSwiftSelftestModel = MKWBSwiftSelftestModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKWBSwiftSelftestCellModel] = []

    private var section1List: [MKWBSwiftPCBAStatusCellModel] = []

    private var section2List: [MKSwiftButtonMsgCellModel] = []

    private var section3List: [MKWBSwiftBatteryInfoCellModel] = []

    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var section5List: [MKSwiftButtonMsgCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - 清除电池数据

    private func batteryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendBatteryResetCommandToDevice()
        })

        let msg = "Are you sure to reset battery?"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: Notification.Name.mk_wb_needDismissAlert.rawValue)
    }

    private func sendBatteryResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKWBSwiftInterface.wb_batteryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.section0List.removeAll()
            self.section1List.removeAll()
            self.section2List.removeAll()
            self.section3List.removeAll()
            self.section4List.removeAll()
            self.section5List.removeAll()
            self.headerList.removeAll()
            self.readDataFromDevice()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func resetMotorState() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKWBSwiftInterface.wb_motorStateReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.section0List.removeAll()
            self.section1List.removeAll()
            self.section2List.removeAll()
            self.section3List.removeAll()
            self.section4List.removeAll()
            self.section5List.removeAll()
            self.headerList.removeAll()
            self.readDataFromDevice()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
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
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()

        for _ in 0 ..< 6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKWBSwiftSelftestCellModel()
        if (Int(dataModel.gps) ?? 0) == 0 && (Int(dataModel.acceData) ?? 0) == 0 {
            cellModel.value0 = "0"
        }
        cellModel.value1 = (Int(dataModel.acceData) ?? 0) == 1 ? "1" : ""
        cellModel.value2 = (Int(dataModel.gps) ?? 0) == 1 ? "2" : ""

        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKWBSwiftPCBAStatusCellModel()
        cellModel.value0 = (Int(dataModel.pcbaStatus) ?? 0) == 0 ? "0" : ""
        cellModel.value1 = (Int(dataModel.pcbaStatus) ?? 0) == 1 ? "1" : ""
        cellModel.value2 = (Int(dataModel.pcbaStatus) ?? 0) == 2 ? "2" : ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 0
        cellModel.msg = "Battery Reset"
        cellModel.buttonTitle = "Reset"
        cellModel.noteMsg = "*After replace with the new battery, need to click \"Reset\", otherwise the low power prompt will be unnormal."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKWBSwiftBatteryInfoCellModel()
        cellModel.msg = "All Cycles Battery Information:"
        let allInfo = dataModel.allInfo
        cellModel.workTimes = MKWBSwiftValue.string(allInfo["workTimes"])
        cellModel.advCount = MKWBSwiftValue.string(allInfo["advCount"])
        cellModel.axisWakeupTimes = MKWBSwiftValue.string(allInfo["axisWakeupTimes"])
        cellModel.blePostionTimes = MKWBSwiftValue.string(allInfo["blePostionTimes"])
        cellModel.gpsPostionTimes = MKWBSwiftValue.string(allInfo["gpsPostionTimes"])
        cellModel.loraSendCount = MKWBSwiftValue.string(allInfo["loraSendCount"])
        cellModel.loraPowerConsumption = MKWBSwiftValue.string(allInfo["loraPowerConsumption"])
        cellModel.batteryPower = MKWBSwiftValue.string(allInfo["batteryPower"])
        cellModel.motorVibrationTimes = MKWBSwiftValue.string(allInfo["motorVibrationTimes"])
        cellModel.redLightTimes = MKWBSwiftValue.string(allInfo["redLightTimes"])
        cellModel.greenLightTimes = MKWBSwiftValue.string(allInfo["greenLightTimes"])
        cellModel.blueLightTimes = MKWBSwiftValue.string(allInfo["blueLightTimes"])
        cellModel.alarm1TotalTime = MKWBSwiftValue.string(allInfo["alarm1TotalTime"])
        cellModel.alarm2TotalTime = MKWBSwiftValue.string(allInfo["alarm2TotalTime"])
        cellModel.motionStationaryTimes = MKWBSwiftValue.string(allInfo["motionStationaryTimes"])
        cellModel.motionMovedTimes = MKWBSwiftValue.string(allInfo["motionMovedTimes"])

        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Motor State"
        cellModel.rightMsg = (dataModel.motorState == 0 ? "Normal" : "Fault")

        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 1
        cellModel.msg = "Reset Motor State"
        cellModel.buttonTitle = "Reset"
        section5List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate

extension MKWBSwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        if indexPath.section == 2 {
            let cellModel = section2List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 3 {
            return 450
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 5 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource

extension MKWBSwiftSelftestController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKWBSwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKWBSwiftPCBAStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKWBSwiftBatteryInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            return cell
        }
        let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
        cell.dataModel = section5List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftButtonMsgCellDelegate
/// 右侧按钮点击事件
extension MKWBSwiftSelftestController: MKSwiftButtonMsgCellDelegate {

    public func mk_buttonMsgCellButtonPressed(_ index: Int) {
        if index == 0 {
            // Battery Reset
            batteryReset()
            return
        }
        if index == 1 {
            // Reset Motor State
            resetMotorState()
            return
        }
    }
}
