//
//  MKWBSwiftSelftestCell.swift
//  MKLoRaWANSwiftWB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

/// 对应 OC `MKWBSelftestCellModel`
public class MKWBSwiftSelftestCellModel {

    public var value0: String = ""

    public var value1: String = ""

    public var value2: String = ""

    public var value3: String = ""

    public var value4: String = ""

    public var value5: String = ""

    public var value6: String = ""

    public var value7: String = ""

    public init() {}
}

// MARK: - Cell

/// Selftest Status cell（对应 OC `MKWBSelftestCell`）
public class MKWBSwiftSelftestCell: MKSwiftBaseCell {

    public var dataModel: MKWBSwiftSelftestCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKWBSwiftSelftestCell {
        let identifier = "MKWBSwiftSelftestCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKWBSwiftSelftestCell {
            return cell
        }
        return MKWBSwiftSelftestCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(valueLabel0)
        contentView.addSubview(valueLabel1)
        contentView.addSubview(valueLabel2)
        contentView.addSubview(valueLabel3)
        contentView.addSubview(valueLabel4)
        contentView.addSubview(valueLabel5)
        contentView.addSubview(valueLabel6)
        contentView.addSubview(valueLabel7)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.top.equalTo(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        valueLabel0.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel)
            make.height.equalTo(valueLabel0.font.lineHeight)
        }
        let labelWidth = (contentView.frame.size.width - 8 * 15) / 7
        valueLabel1.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(labelWidth)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(valueLabel1.font.lineHeight)
        }
        valueLabel2.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel1.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel2.font.lineHeight)
        }
        valueLabel3.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel2.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel3.font.lineHeight)
        }
        valueLabel4.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel3.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel4.font.lineHeight)
        }
        valueLabel5.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel4.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel5.font.lineHeight)
        }
        valueLabel6.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel5.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel6.font.lineHeight)
        }
        valueLabel7.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel6.snp.right).offset(15)
            make.width.equalTo(labelWidth)
            make.centerY.equalTo(valueLabel1)
            make.height.equalTo(valueLabel7.font.lineHeight)
        }
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        valueLabel0.text = MKValid.safeString(dataModel.value0)
        valueLabel1.text = MKValid.safeString(dataModel.value1)
        valueLabel2.text = MKValid.safeString(dataModel.value2)
        valueLabel3.text = MKValid.safeString(dataModel.value3)
        valueLabel4.text = MKValid.safeString(dataModel.value4)
        valueLabel5.text = MKValid.safeString(dataModel.value5)
        valueLabel6.text = MKValid.safeString(dataModel.value6)
        valueLabel7.text = MKValid.safeString(dataModel.value7)
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.text = "Selftest Status:"
        return msgLabel
    }()

    private lazy var valueLabel0 = fetchValueLabel()

    private lazy var valueLabel1 = fetchValueLabel()

    private lazy var valueLabel2 = fetchValueLabel()

    private lazy var valueLabel3 = fetchValueLabel()

    private lazy var valueLabel4 = fetchValueLabel()

    private lazy var valueLabel5 = fetchValueLabel()

    private lazy var valueLabel6 = fetchValueLabel()

    private lazy var valueLabel7 = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(13)
        return label
    }
}
