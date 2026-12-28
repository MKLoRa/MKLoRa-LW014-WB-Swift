//
//  MKWBSwiftAlarmFunctionV107Controller.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Alarm Settings 页（对应 OC `MKWBAlarmFunctionV107Controller`）
/// 固件 >= V1.0.7 时使用，单个报警类型的独立配置页
public class MKWBSwiftAlarmFunctionV107Controller: MKSwiftBaseViewController {

    /// 0:Alarm1 1:Alarm2
    public var alartType: Int = 0

    private lazy var dataModel: MKWBSwiftAlarmFunctionV107Model =
        MKWBSwiftAlarmFunctionV107Model(alarmType: alartType)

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

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var section5List: [MKSwiftTextFieldCellModel] = []

    private var section6List: [MKSwiftNormalTextCellModel] = []

    private var section7List: [MKSwiftTextFieldCellModel] = []

    private var section8List: [MKSwiftNormalTextCellModel] = []

    private var section9List: [MKSwiftTextFieldCellModel] = []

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

    private func alarmTypeMsg() -> String {
        "Alarm\(alartType + 1)"
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "\(alarmTypeMsg()) Trigger Mode"
        cellModel.dataList = triggerModeList()
        cellModel.dataListIndex = dataModel.alarmTriggerMode
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKWBSwiftAlarmFunctionCellModel()
        cellModel.index = 0
        cellModel.msg = "Exit \(alarmTypeMsg())"
        cellModel.exitTime = dataModel.exitAlarmTime
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextButtonCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Positioning Strategy Of \(alarmTypeMsg())"
        cellModel1.dataList = ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
        cellModel1.dataListIndex = dataModel.alarmStrategy
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextButtonCellModel()
        cellModel2.index = 2
        cellModel2.msg = "\(alarmTypeMsg()) Reporting Data Logic"
        cellModel2.dataList = ["Continuous alarm", "Exit by report count", "Exit by alarm duration"]
        cellModel2.buttonLabelFont = MKFont.font(11)
        cellModel2.dataListIndex = dataModel.logic
        section2List.append(cellModel2)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Notify Event On \(alarmTypeMsg()) Start"
        cellModel1.isOn = dataModel.alarmStart
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Notify Event On \(alarmTypeMsg()) End"
        cellModel2.isOn = dataModel.alarmEnd
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Continuous Alarm Settings"
        cellModel.showRightIcon = false
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Report Interval"
        cellModel.textPlaceholder = "10~600"
        cellModel.maxLength = 3
        cellModel.textFieldType = .realNumberOnly
        cellModel.unit = "s"
        cellModel.textFieldValue = dataModel.continuousInterval
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Exit By Report Count Settings"
        cellModel.showRightIcon = false
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Max. Report Count"
        cellModel1.textPlaceholder = "1~255"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = dataModel.exitByReportCount
        cellModel1.maxLength = 3
        cellModel1.unit = "Times"
        section7List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Report Interval"
        cellModel2.textPlaceholder = "10~600"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = dataModel.exitByReportInterval
        cellModel2.maxLength = 3
        cellModel2.unit = "s"
        section7List.append(cellModel2)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Exit By Alarm Duration Settings"
        cellModel.showRightIcon = false
        section8List.append(cellModel)
    }

    private func loadSection9Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 3
        cellModel1.msg = "Max. Alarm Duration"
        cellModel1.textPlaceholder = "10~65535"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = dataModel.exitByAlarmDuration
        cellModel1.maxLength = 5
        cellModel1.unit = "s"
        section9List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 4
        cellModel2.msg = "Report Interval"
        cellModel2.textPlaceholder = "10~600"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = dataModel.exitByAlarmReportInterval
        cellModel2.maxLength = 3
        cellModel2.unit = "s"
        section9List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "\(alarmTypeMsg()) Settings"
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
extension MKWBSwiftAlarmFunctionV107Controller: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 4 || section == 6 || section == 8 {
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
extension MKWBSwiftAlarmFunctionV107Controller: UITableViewDataSource {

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
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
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
extension MKWBSwiftAlarmFunctionV107Controller: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Alarm Trigger Mode
            let cellModel = section0List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarmTriggerMode = dataListIndex
            return
        }
        if index == 1 {
            // Positioning Strategy Of Alarm
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.alarmStrategy = dataListIndex
            return
        }
        if index == 2 {
            // Alarm Reporting Data Logic
            let cellModel = section2List[1]
            cellModel.dataListIndex = dataListIndex
            dataModel.logic = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKWBSwiftAlarmFunctionV107Controller: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Continuous Alarm Settings - Report Interval
            dataModel.continuousInterval = textValue
            let cellModel = section5List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            // Exit By Report Count Settings - Max. Report Count
            dataModel.exitByReportCount = textValue
            let cellModel = section7List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 2 {
            // Exit By Report Count Settings - Report Interval
            dataModel.exitByReportInterval = textValue
            let cellModel = section7List[1]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 3 {
            // Exit By Alarm Duration Settings - Max. Alarm Duration
            dataModel.exitByAlarmDuration = textValue
            let cellModel = section9List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 4 {
            // Exit By Alarm Duration Settings - Report Interval
            dataModel.exitByAlarmReportInterval = textValue
            let cellModel = section9List[1]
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
extension MKWBSwiftAlarmFunctionV107Controller: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Notify Event On Alarm Start
            dataModel.alarmStart = isOn
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Notify Event On Alarm End
            dataModel.alarmEnd = isOn
            let cellModel = section3List[1]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKWBSwiftAlarmFunctionCellDelegate
extension MKWBSwiftAlarmFunctionV107Controller: MKWBSwiftAlarmFunctionCellDelegate {

    public func wb_exitAlarmTypeChanged(_ index: Int, value: String) {
        if index == 0 {
            // Exit Alarm1
            dataModel.exitAlarmTime = value
            let cellModel = section1List[0]
            cellModel.exitTime = value
            return
        }
    }
}
