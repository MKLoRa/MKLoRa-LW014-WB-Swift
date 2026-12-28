//
//  MKWBSwiftAlarmFunctionController.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Alarm Function 页（对应 OC `MKWBAlarmFunctionController`）
/// 固件 < V1.0.7 时使用，一页同时配置 Alarm1、Alarm2
public class MKWBSwiftAlarmFunctionController: MKSwiftBaseViewController {

    private lazy var dataModel: MKWBSwiftAlarmFunctionModel = MKWBSwiftAlarmFunctionModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKWBSwiftAlarmFunctionCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKWBSwiftAlarmFunctionCellModel] = []

    private var section7List: [MKSwiftTextButtonCellModel] = []

    private var section8List: [MKSwiftTextFieldCellModel] = []

    private var section9List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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

    private func saveDataToDevice() {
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()
        loadSection9Datas()

        for _ in 0 ..< 10 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Alarm1 Trigger Mode"
        cellModel.dataList = triggerModeList()
        cellModel.dataListIndex = dataModel.alarm1TriggerMode
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKWBSwiftAlarmFunctionCellModel()
        cellModel.index = 0
        cellModel.msg = "Exit Alarm1"
        cellModel.exitTime = dataModel.exitAlarm1Time
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Positioning Strategy Of Alarm1"
        cellModel.dataList = ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
        cellModel.dataListIndex = dataModel.alarm1Strategy
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Report Interval Of Alarm1"
        cellModel.textPlaceholder = "10~600"
        cellModel.maxLength = 3
        cellModel.textFieldType = .realNumberOnly
        cellModel.unit = "s"
        cellModel.textFieldValue = dataModel.alarm1ReportInterval
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Notify Event On Alarm1 Start"
        cellModel1.isOn = dataModel.alarm1Start
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Notify Event On Alarm1 End"
        cellModel2.isOn = dataModel.alarm1End
        section4List.append(cellModel2)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Alarm2 Trigger Mode"
        cellModel.dataList = triggerModeList()
        cellModel.dataListIndex = dataModel.alarm2TriggerMode
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKWBSwiftAlarmFunctionCellModel()
        cellModel.index = 1
        cellModel.msg = "Exit Alarm2"
        cellModel.exitTime = dataModel.exitAlarm2Time
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 3
        cellModel.msg = "Positioning Strategy Of Alarm2"
        cellModel.dataList = ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
        cellModel.dataListIndex = dataModel.alarm2Strategy
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = "Report Interval Of Alarm2"
        cellModel.textPlaceholder = "10~600"
        cellModel.maxLength = 3
        cellModel.textFieldType = .realNumberOnly
        cellModel.unit = "s"
        cellModel.textFieldValue = dataModel.alarm2ReportInterval
        section8List.append(cellModel)
    }

    private func loadSection9Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Notify Event On Alarm2 Start"
        cellModel1.isOn = dataModel.alarm2Start
        section9List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Notify Event On Alarm2 End"
        cellModel2.isOn = dataModel.alarm2End
        section9List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alarm Function"
        rightButton.setImage(MKWBSwiftResource.icon(name: "wb_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func triggerModeList() -> [String] {
        ["Single Click", "Double Clicks", "Triple Clicks", "Four Clicks",
         "Five Clicks", "Six Clicks", "Seven Clicks", "Eight Clicks",
         "Nine Clicks", "Ten Clicks", "Long Press 1s", "Long Press 2s",
         "Long Press 3s", "Long Press 4s", "Long Press 5s", "Long Press 6s",
         "Long Press 7s", "Long Press 8s", "Long Press 9s", "Long Press 10s"]
    }
}

// MARK: - UITableViewDelegate
extension MKWBSwiftAlarmFunctionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 5 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKWBSwiftAlarmFunctionController: UITableViewDataSource {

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
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        if section == 8 {
            return section8List.count
        }
        if section == 9 {
            return section9List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKWBSwiftAlarmFunctionCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKWBSwiftAlarmFunctionCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section9List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKWBSwiftAlarmFunctionController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Alarm1 Trigger Mode
            let cellModel = section0List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarm1TriggerMode = dataListIndex
            return
        }
        if index == 1 {
            // Positioning Strategy Of Alarm1
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarm1Strategy = dataListIndex
            return
        }
        if index == 2 {
            // Alarm2 Trigger Mode
            let cellModel = section5List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarm2TriggerMode = dataListIndex
            return
        }
        if index == 3 {
            // Positioning Strategy Of Alarm2
            let cellModel = section7List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarm2Strategy = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKWBSwiftAlarmFunctionController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Report Interval Of Alarm1
            dataModel.alarm1ReportInterval = textValue
            let cellModel = section3List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            // Report Interval Of Alarm2
            dataModel.alarm2ReportInterval = textValue
            let cellModel = section8List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKWBSwiftAlarmFunctionController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Notify Event On Alarm1 Start
            dataModel.alarm1Start = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Notify Event On Alarm1 End
            dataModel.alarm1End = isOn
            let cellModel = section4List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Notify Event On Alarm2 Start
            dataModel.alarm2Start = isOn
            let cellModel = section9List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 3 {
            // Notify Event On Alarm2 End
            dataModel.alarm2End = isOn
            let cellModel = section9List[1]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKWBSwiftAlarmFunctionCellDelegate
extension MKWBSwiftAlarmFunctionController: MKWBSwiftAlarmFunctionCellDelegate {

    public func wb_exitAlarmTypeChanged(_ index: Int, value: String) {
        if index == 0 {
            // Exit Alarm1
            dataModel.exitAlarm1Time = value
            let cellModel = section1List[0]
            cellModel.exitTime = value
            return
        }
        if index == 1 {
            // Exit Alarm2
            dataModel.exitAlarm2Time = value
            let cellModel = section6List[0]
            cellModel.exitTime = value
            return
        }
    }
}
