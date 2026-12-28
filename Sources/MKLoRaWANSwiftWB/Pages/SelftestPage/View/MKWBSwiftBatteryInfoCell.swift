//
//  MKWBSwiftBatteryInfoCell.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

/// 对应 OC `MKWBBatteryInfoCellModel`
public class MKWBSwiftBatteryInfoCellModel {

    public var msg: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var blePostionTimes: String = ""

    public var gpsPostionTimes: String = ""

    public var axisWakeupTimes: String = ""

    public var motorVibrationTimes: String = ""

    public var redLightTimes: String = ""

    public var greenLightTimes: String = ""

    public var blueLightTimes: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    /// ALARM1累计触发时长
    public var alarm1TotalTime: String = ""

    /// ALARM2累计触发时长
    public var alarm2TotalTime: String = ""

    /// 运动模式静止定位次数
    public var motionStationaryTimes: String = ""

    /// 运动模式运动定位次数
    public var motionMovedTimes: String = ""

    public init() {}
}

// MARK: - Cell

/// All Cycles Battery Information cell（对应 OC `MKWBBatteryInfoCell`）
public class MKWBSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKWBSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKWBSwiftBatteryInfoCell {
        let identifier = "MKWBSwiftBatteryInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKWBSwiftBatteryInfoCell {
            return cell
        }
        return MKWBSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(axisPostionLabel)
        contentView.addSubview(blePostionLabel)
        contentView.addSubview(gpsPostionLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(batteryPowerLabel)
        contentView.addSubview(motorVibrationTimesLabel)
        contentView.addSubview(redLightTimesLabel)
        contentView.addSubview(greenLightTimesLabel)
        contentView.addSubview(blueLightTimesLabel)

        contentView.addSubview(alarm1TotalTimeLabel)
        contentView.addSubview(alarm2TotalTimeLabel)
        contentView.addSubview(motionStationaryTimesLabel)
        contentView.addSubview(motionMovedTimesLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(workTimeLabel.font.lineHeight)
        }
        advCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(advCountLabel.font.lineHeight)
        }
        blePostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(blePostionLabel.font.lineHeight)
        }
        gpsPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(blePostionLabel.snp.bottom).offset(10)
            make.height.equalTo(gpsPostionLabel.font.lineHeight)
        }
        axisPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(axisPostionLabel.font.lineHeight)
        }
        motorVibrationTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(axisPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(motorVibrationTimesLabel.font.lineHeight)
        }
        redLightTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(motorVibrationTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(redLightTimesLabel.font.lineHeight)
        }
        greenLightTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(redLightTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(greenLightTimesLabel.font.lineHeight)
        }
        blueLightTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(greenLightTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(blueLightTimesLabel.font.lineHeight)
        }

        alarm1TotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(blueLightTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(alarm1TotalTimeLabel.font.lineHeight)
        }
        alarm2TotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(alarm1TotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(alarm2TotalTimeLabel.font.lineHeight)
        }
        motionStationaryTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(alarm2TotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(motionStationaryTimesLabel.font.lineHeight)
        }
        motionMovedTimesLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(motionStationaryTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(motionMovedTimesLabel.font.lineHeight)
        }

        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(motionMovedTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(loraSendCountLabel.font.lineHeight)
        }
        loraPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(loraPowerLabel.font.lineHeight)
        }
        batteryPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(batteryPowerLabel.font.lineHeight)
        }
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        blePostionLabel.text = MKValid.safeString(dataModel.blePostionTimes) + " s"
        gpsPostionLabel.text = MKValid.safeString(dataModel.gpsPostionTimes) + " s"
        axisPostionLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + " s"
        motorVibrationTimesLabel.text = MKValid.safeString(dataModel.motorVibrationTimes) + " s"
        redLightTimesLabel.text = MKValid.safeString(dataModel.redLightTimes) + " s"
        greenLightTimesLabel.text = MKValid.safeString(dataModel.greenLightTimes) + " s"
        blueLightTimesLabel.text = MKValid.safeString(dataModel.blueLightTimes) + " s"

        alarm1TotalTimeLabel.text = MKValid.safeString(dataModel.alarm1TotalTime) + " s"
        alarm2TotalTimeLabel.text = MKValid.safeString(dataModel.alarm2TotalTime) + " s"
        motionStationaryTimesLabel.text = MKValid.safeString(dataModel.motionStationaryTimes) + " times"
        motionMovedTimesLabel.text = MKValid.safeString(dataModel.motionMovedTimes) + " times"

        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(Int(dataModel.batteryPower) ?? 0) * 0.001,
                                        "mAH")
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var axisPostionLabel = fetchValueLabel()

    private lazy var blePostionLabel = fetchValueLabel()

    private lazy var gpsPostionLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerLabel = fetchValueLabel()

    private lazy var batteryPowerLabel = fetchValueLabel()

    private lazy var motorVibrationTimesLabel = fetchValueLabel()

    private lazy var redLightTimesLabel = fetchValueLabel()

    private lazy var greenLightTimesLabel = fetchValueLabel()

    private lazy var blueLightTimesLabel = fetchValueLabel()

    private lazy var alarm1TotalTimeLabel = fetchValueLabel()

    private lazy var alarm2TotalTimeLabel = fetchValueLabel()

    private lazy var motionStationaryTimesLabel = fetchValueLabel()

    private lazy var motionMovedTimesLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
