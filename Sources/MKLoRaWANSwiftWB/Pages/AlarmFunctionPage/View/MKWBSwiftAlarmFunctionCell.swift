//
//  MKWBSwiftAlarmFunctionCell.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 退出报警时间行模型（对应 OC `MKWBAlarmFunctionCellModel`）
public class MKWBSwiftAlarmFunctionCellModel {

    public var index: Int = 0

    public var msg: String = ""

    /// 退出报警长按时间，5~15
    public var exitTime: String = ""

    public init() {}
}

/// 退出报警时间行代理（对应 OC `MKWBAlarmFunctionCellDelegate`）
public protocol MKWBSwiftAlarmFunctionCellDelegate: AnyObject {

    func wb_exitAlarmTypeChanged(_ index: Int, value: String)
}

/// 退出报警时间行（对应 OC `MKWBAlarmFunctionCell`）
/// 公共库没有对应的 Cell，这里按 OC 的布局自绘
public class MKWBSwiftAlarmFunctionCell: MKSwiftBaseCell {

    public var dataModel: MKWBSwiftAlarmFunctionCellModel? {
        didSet {
            guard let dataModel = dataModel else { return }
            msgLabel.text = dataModel.msg
            textField.text = dataModel.exitTime
        }
    }

    public weak var delegate: MKWBSwiftAlarmFunctionCellDelegate?

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKWBSwiftAlarmFunctionCell {
        let identifier = "MKWBSwiftAlarmFunctionCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKWBSwiftAlarmFunctionCell {
            return cell
        }

        return MKWBSwiftAlarmFunctionCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Init

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(pressLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(14).lineHeight)
        }
        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(15)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.centerY.equalTo(contentView)
            make.height.equalTo(25)
        }
        pressLabel.snp.remakeConstraints { make in
            make.right.equalTo(textField.snp.left).offset(-5)
            make.width.equalTo(70)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(14))
        msgLabel.textAlignment = .left
        return msgLabel
    }()

    private lazy var pressLabel: UILabel = {
        let pressLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(12))
        pressLabel.textAlignment = .right
        pressLabel.text = "Long press"
        return pressLabel
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.placeholder = "5~15"
        textField.maxLength = 2
        textField.font = MKFont.font(15)
        textField.textAlignment = .center
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            guard let dataModel = self.dataModel else { return }
            self.delegate?.wb_exitAlarmTypeChanged(dataModel.index, value: text)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let unitLabel = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(12))
        unitLabel.textAlignment = .left
        unitLabel.text = "s"
        return unitLabel
    }()
}
