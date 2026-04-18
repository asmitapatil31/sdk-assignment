//
//  VCAlertView.swift
//  sdkassignment
//
//  Created by Asmita Patil on 17/04/26.
//


import UIKit
public var alerts: [VCAlertView] = []
public typealias ToastActioncompletion = (_ index: Int, _ action: ToastAction) -> Void

public class VCAlertView: UIView {
    public static let shared: VCAlertView = VCAlertView()

    private var messageLabel: UILabel?
    private var actionButton: UIButton?
    private var completionHandler: ToastActioncompletion?
    private var action: ToastAction?

    private var statciFrame: CGRect!

    func initView(with action: ToastAction? = nil, toastActioncompletion: ToastActioncompletion? = nil) {
        self.action = action
        self.completionHandler = toastActioncompletion
        self.tag = 10 + alerts.count
        self.backgroundColor = VBAlertViewManager.style.backgroundColor

        let label = UILabel()
        label.text = ""
        label.textAlignment = VBAlertViewManager.style.textAlignment
        label.textColor = VBAlertViewManager.style.textColor
        label.font = VBAlertViewManager.style.font
        label.numberOfLines = 5
        label.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: self.topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -8),
            label.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 16),
        ])

        messageLabel = label

        if let action {
            let button = UIButton(type: .custom)
            button.titleLabel?.font = VBAlertViewManager.style.actionFont
            button.tintColor = action.textColor
            button.setTitle(action.title, for: .normal)
            button.backgroundColor = action.backgroundColor
            button.setTitleColor(action.textColor, for: .normal)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.layer.cornerRadius = 8
            button.addTarget(self, action: #selector(dismiss), for: .touchUpInside)
            self.addSubview(button)
            NSLayoutConstraint.activate([
                button.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -16),
                button.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: 8),
                button.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            ])
            button.setContentHuggingPriority(UILayoutPriority.init(1000), for: .horizontal)
            button.setContentCompressionResistancePriority(UILayoutPriority.init(1000), for: .horizontal)
            label.textAlignment = .left
            if #available(iOS 15.0, *) {
                var configuration = UIButton.Configuration.plain()
                configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
                button.configuration = configuration
            } else {
                button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
            }
            self.actionButton = button
        } else {
            NSLayoutConstraint.activate([
                label.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -16)
            ])
            let gesture = UITapGestureRecognizer(target: self, action: #selector(dismiss))
            self.addGestureRecognizer(gesture)
        }

    }

    func set(message: String) {
        guard let messageLabel else {
            return
        }
        messageLabel.text = message
    }

    @discardableResult
    public func showAlert(message: String, with action: ToastAction? = nil, isTemporary: Bool = true, position: VBAlertViewPosition = VBAlertViewManager.style.position, toastActioncompletion: ToastActioncompletion? = nil) -> VCAlertView? {

        guard message != "" else {
            return nil
        }
        // Find a key window from active or inactive foreground scenes without using deprecated UIApplication.shared.windows
        let window: UIWindow? = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }

        guard let window else {
            return nil
        }

        let topPadding = window.safeAreaInsets.top

        let xPOS = (window.bounds.size.width / 2) - 62.5
        var yPOS: CGFloat = 11

        if position == .bottom {
            yPOS = window.bounds.size.height + 50
        }

        let statciFrame = CGRect(x: xPOS, y: yPOS, width: 125, height: 37)

        let view = VCAlertView(frame: statciFrame)
        view.initView(with: action, toastActioncompletion: toastActioncompletion)
        view.statciFrame = statciFrame
        view.layer.shadowColor = VBAlertViewManager.style.shadow.shadowColor.cgColor
        view.layer.shadowOffset = VBAlertViewManager.style.shadow.shadowOffset
        view.layer.shadowRadius = VBAlertViewManager.style.shadow.shadowRadius
        view.layer.shadowOpacity = VBAlertViewManager.style.shadow.shadowOpacity

        DispatchQueue.main.async {
            window.addSubview(view)
            view.layoutIfNeeded()

            if VBAlertViewManager.style.roundedCorner {
                view.layer.cornerRadius = view.frame.size.height / 2
            } else {
                view.layer.cornerRadius = VBAlertViewManager.style.cornerRadius
            }

            UIView.animate(withDuration: 0.2, delay: 0) {
                var widthToSKip: CGFloat = 0
                view.actionButton?.layoutIfNeeded()
                var btnHeight: CGFloat = 0
                if let btn = view.actionButton {
                    widthToSKip = (btn.frame.size.width + 24)
                    btnHeight = btn.frame.size.height
                }
                let size =  message.height(withConstrainedWidth: window.bounds.size.width - (64 + widthToSKip), font: VBAlertViewManager.style.font)
                var height: CGFloat = 0
                if size.height > btnHeight {
                    height = size.height + 20
                } else {
                    height = btnHeight + (action?.backgroundColor == .clear ? 20 : 20)
                }
                var width = size.width + (40 + widthToSKip)
                if width > (window.bounds.size.width - 32) {
                    width = (window.bounds.size.width - 32)
                }
                let x = (window.bounds.size.width / 2) - (width / 2)

                var yPOS: CGFloat = topPadding
                if position == .bottom {
                    yPOS = window.bounds.size.height - (window.safeAreaInsets.bottom + VBAlertViewManager.style.bottomPadding + 10 + height)
                }

                view.frame = CGRect(x: x, y: yPOS, width: width, height: height)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                view.set(message: message)
                view.layoutIfNeeded()
                if VBAlertViewManager.style.roundedCorner {
                    view.layer.cornerRadius = view.frame.size.height / 2
                } else {
                    view.layer.cornerRadius = VBAlertViewManager.style.cornerRadius
                }
            }
            alerts.append(view)
            if isTemporary {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.07) {
                    view.dismiss()
                }
            }
        }

        return view
    }

    @objc func dismiss() {
        set(message: "")
        actionButton?.isHidden = true
        UIView.animate(withDuration: 0.2, delay: 0) {
            self.frame = self.statciFrame
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.removeFromSuperview()
            alerts.removeAll(where: { $0.tag == self.tag })
        }

        if let completionHandler {
            if let action {
                completionHandler(0, action)
            }
        }
    }
}

extension String {

    public func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGSize {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        return self.boundingRect(with: constraintRect, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil).size

    }

    @discardableResult
    public func showAlert(with action: ToastAction? = nil, isTemporary: Bool = true, position: VBAlertViewPosition = VBAlertViewManager.style.position, toastActioncompletion: ToastActioncompletion? = nil) -> VCAlertView? {
        VCAlertView.shared.showAlert(message: self, with: action, isTemporary: isTemporary, position: position, toastActioncompletion: toastActioncompletion)
    }
}

public class VBAlertViewManager {
    public static let style = VBAlertViewManager()
    public var textColor: UIColor = .white
    public var textAlignment: NSTextAlignment = .center
    public var backgroundColor: UIColor = .black
    public var shadow: VBAlertViewShadow = VBAlertViewShadow(shadowColor: .clear, shadowOffset: .zero, shadowRadius: 0, shadowOpacity: 0)
    public var cornerRadius: CGFloat = 10
    public var roundedCorner: Bool = true
    public var font: UIFont = UIFont(name: "Mulish-Regular", size: 16) ?? .systemFont(ofSize: 16)
    public var actionFont: UIFont = UIFont(name: "Mulish-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)

    public var position: VBAlertViewPosition = .top

    public var bottomPadding: CGFloat = 0
}

public enum VBAlertViewPosition {
    case top
    case center
    case bottom
}

public struct VBAlertViewShadow {
    public var shadowColor: UIColor
    public var shadowOffset: CGSize
    public var shadowRadius: CGFloat
    public var shadowOpacity: Float
}

public struct ToastAction {
    public var title: String
    public var textColor: UIColor
    public var backgroundColor: UIColor

    public init(title: String, textColor: UIColor, backgroundColor: UIColor) {
        self.title = title
        self.textColor = textColor
        self.backgroundColor = backgroundColor
    }
}

