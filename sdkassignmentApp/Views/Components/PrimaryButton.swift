
import SwiftUI


struct Shadow {
    var color: Color
    var radius: CGFloat
    var x: CGFloat
    var y: CGFloat
}


struct PrimaryButtonConfig {
    enum State {
        case disabled
        case enabled
        case loading
        case failure
        case success
    }
    
    enum ButtonStyle {
        case defaultStyle
        case LeftAligned
        case FullLeftAligned
    }
    
    enum ButtonType {
        case full
        case compact
    }
    
    var font: Font = .Mulish(16).bold()
    var rightIconFont: Font = .Mulish(16).weight(.medium)
    var foreground: any ShapeStyle = Color.dark
    var disabledForeground: any ShapeStyle = .dark200
    
    var background: Background = .solid(.dark)
    var disabledBackground: Background = .solid(.dark50)
    var tint: Color = .dark
    var leftIconEnableTint: Color = .white
    var disabledTint: Color = .dark200
    
    var leftIcon: Image? = nil
    var rightIcon: Image? = nil
    
    var spacing: CGFloat = 12
    var iconHeight: CGFloat? = nil
    var iconWidth: CGFloat? = nil
    var verticalPadding: CGFloat = 15
    var horizontalPadding: CGFloat = 15
    
    var clipShape: ClipShapeVMD.CornerType = .roundedRect(12, .circular)
    var stroke: ClipShapeVMD.Style? = nil
    
    var type: ButtonType = .full
    
    var style: ButtonStyle = .defaultStyle
    
    var shadow: Shadow = Shadow(color: .clear, radius: 0, x: 0, y: 0)
    
    var state: State = .enabled
    var lineLimit: Int? = nil
    var isShowUnderline: Bool = false
}


struct PrimaryButton: View {
    
    var title: LocalizedStringKey
    var onAction: () -> Void = { }

    private var config: PrimaryButtonConfig
    
    init(
        title: LocalizedStringKey,
        config: PrimaryButtonConfig = PrimaryButtonConfig()
    ) {
        self.title = title
        self.config = config
    }
    
    
    var body: some View {
        Button {
            if config.state == .enabled {
                onAction()
            }
        } label: {
            switch config.state {
            case .disabled:
                DisabledButton()
                    .contentShape(.rect)
            case .enabled:
                NormalButton()
                    .contentShape(.rect)
            case .loading:
                LoadingButton()
                    .contentShape(.rect)
            case .failure:
                FailureButton()
                    .contentShape(.rect)
            case .success:
                SuccessButton()
                    .contentShape(.rect)
            }
        }
        .disabled(config.state == .disabled)
        .buttonStyle(TapAnimation())
    }
    
    private func DisabledButton() -> some View {
        HStack(spacing: config.spacing) {
            if let leftIcon = config.leftIcon {
                leftIcon
                    .if(config.iconWidth != nil && config.iconWidth != nil) {
                        $0.resizable()
                            .frame(width: config.iconWidth, height: config.iconHeight)
                    }
                    .tint(config.disabledTint)
                    .foregroundStyle(config.disabledTint)
                    .font(config.font)
            }
            
            Text(title)
                .foregroundStyle(config.disabledForeground)
                .font(config.font)
            if config.style == .LeftAligned {
                Spacer()
            }
            if let rightIcon = config.rightIcon {
                rightIcon
                    .if(config.iconWidth != nil && config.iconWidth != nil) {
                        $0.resizable()
                            .frame(width: config.iconWidth, height: config.iconHeight)
                    }
                    .tint(config.disabledTint)
                    .foregroundStyle(config.disabledTint)
                    .font(config.font)
            }
            
            
            if config.style == .FullLeftAligned {
                Spacer()
            }
        }
        .padding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .if(config.type == .full) {
            $0.frame(maxWidth: .infinity)
        }
        .background(config.disabledBackground)
        .clipShape(type: config.clipShape, strokeStyle: config.stroke)
        .shadow(color: config.shadow.color, radius: config.shadow.radius, x: config.shadow.x, y: config.shadow.y)
        .tint(config.disabledTint)
    }
    
    private func NormalButton() -> some View {
        HStack(spacing: config.spacing) {
            if let leftIcon = config.leftIcon {
                leftIcon
                    .if(config.iconWidth != nil && config.iconWidth != nil) {
                        $0.resizable()
                            .frame(width: config.iconWidth, height: config.iconHeight)
                    }
                    .tint(config.leftIconEnableTint)
                    .foregroundStyle(config.leftIconEnableTint)
                    .font(config.font)
            }
            
            Text(title)
                .foregroundStyle(config.foreground)
                .font(config.font)
                .lineLimit(config.lineLimit)
                .underline(config.isShowUnderline ? true : false)
                .if(config.style == .LeftAligned) {
                    $0.frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
            
            if let rightIcon = config.rightIcon {
                rightIcon
                    .if(config.iconWidth != nil && config.iconWidth != nil) {
                        $0.resizable()
                            .frame(width: config.iconWidth, height: config.iconHeight)
                    }
                    .tint(config.tint)
                    .foregroundStyle(config.tint)
                    .font(config.font)
            }
            
            if config.style == .FullLeftAligned {
                Spacer()
            }
        }
        .padding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .if(config.type == .full) {
            $0.frame(maxWidth: .infinity)
        }
        .background(config.background)
        .clipShape(type: config.clipShape, strokeStyle: config.stroke)
        .shadow(color: config.shadow.color, radius: config.shadow.radius, x: config.shadow.x, y: config.shadow.y)
        .tint(config.tint)
    }
    
    private func LoadingButton() -> some View {
        HStack(spacing: config.spacing) {
            ProgressView()
                .tint(.dark)
        }
        .padding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .if(config.type == .full) {
            $0.frame(maxWidth: .infinity)
        }
        .background(config.background)
        .clipShape(type: config.clipShape, strokeStyle: config.stroke)
        .shadow(color: config.shadow.color, radius: config.shadow.radius, x: config.shadow.x, y: config.shadow.y)
        .tint(config.tint)
    }
    
    private func FailureButton() -> some View {
        HStack(spacing: config.spacing) {
            
            Image(systemName: "xmark.circle.fill")
                .font(config.font)
                .foregroundStyle(.redError, .white)
            
            Text(title)
                .foregroundStyle(.appBackground)
                .font(config.font)
            
            if config.style == .LeftAligned {
                Spacer()
            }
        }
        .padding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .if(config.type == .full) {
            $0.frame(maxWidth: .infinity)
        }
        .background(.redError)
        .clipShape(type: config.clipShape, strokeStyle: config.stroke)
        .shadow(color: config.shadow.color, radius: config.shadow.radius, x: config.shadow.x, y: config.shadow.y)
        .tint(config.tint)
    }
    
    private func SuccessButton() -> some View {
        HStack(spacing: config.spacing) {
            
            Image(systemName: "checkmark.circle.fill")
                .font(config.font)
                .foregroundStyle(.green, .white)
            
            Text(title)
                .foregroundStyle(.appBackground)
                .font(config.font)
            
            if config.style == .LeftAligned {
                Spacer()
            }
        }
        .padding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .if(config.type == .full) {
            $0.frame(maxWidth: .infinity)
        }
        .background(.green)
        .clipShape(type: config.clipShape, strokeStyle: config.stroke)
        .shadow(color: config.shadow.color, radius: config.shadow.radius, x: config.shadow.x, y: config.shadow.y)
        .tint(config.tint)
    }
    
    
    func font(_ font: Font) -> PrimaryButton {
        var copy = self
        copy.config.font = font
        return copy
    }
    
    func foregroundStyle(_ style: any ShapeStyle) -> PrimaryButton {
        var copy = self
        copy.config.foreground = style
        return copy
    }
    
    func background(_ background: Background) -> PrimaryButton {
        var copy = self
        copy.config.background = background
        return copy
    }
    
    func tint(_ color: Color) -> PrimaryButton {
        var copy = self
        copy.config.tint = color
        return copy
    }
    
    func underline(_ isShow: Bool) -> PrimaryButton {
        var copy = self
        copy.config.isShowUnderline = isShow
        return copy
    }
    
    func leftIconEnableTint(_ color: Color) -> PrimaryButton {
        var copy = self
        copy.config.leftIconEnableTint = color
        return copy
    }
    
    func leftIcon(_ icon: Image?) -> PrimaryButton {
        var copy = self
        copy.config.leftIcon = icon
        return copy
    }
    
    func rightIcon(_ icon: Image) -> PrimaryButton {
        var copy = self
        copy.config.rightIcon = icon
        return copy
    }
    
    func spacing(_ spacing: CGFloat) -> PrimaryButton {
        var copy = self
        copy.config.spacing = spacing
        return copy
    }
    
    func verticalSpace(_ space: CGFloat) -> PrimaryButton {
        var copy = self
        copy.config.verticalPadding = space
        return copy
    }
    
    func lineLimit(_ limit: Int) -> PrimaryButton {
        var copy = self
        copy.config.lineLimit = limit
        return copy
    }
    
    func horizontalSpace(_ space: CGFloat) -> PrimaryButton {
        var copy = self
        copy.config.horizontalPadding = space
        return copy
    }
    
    func iconHeight(_ height: CGFloat) -> PrimaryButton {
        var copy = self
        copy.config.iconHeight = height
        return copy
    }
    
    func iconWidth(_ width: CGFloat) -> PrimaryButton {
        var copy = self
        copy.config.iconWidth = width
        return copy
    }
    
    func clipShape(_ shape: ClipShapeVMD.CornerType) -> PrimaryButton {
        var copy = self
        copy.config.clipShape = shape
        return copy
    }
    
    func stroke(_ style: ClipShapeVMD.Style) -> PrimaryButton {
        var copy = self
        copy.config.stroke = style
        return copy
    }
    
    func type(_ type: PrimaryButtonConfig.ButtonType) -> PrimaryButton {
        var copy = self
        copy.config.type = type
        return copy
    }
    
    func buttonStyle(_ style: PrimaryButtonConfig.ButtonStyle) -> PrimaryButton {
        var copy = self
        copy.config.style = style
        return copy
    }
    
    func shadow(_ shadow: Shadow) -> PrimaryButton {
        var copy = self
        copy.config.shadow = shadow
        return copy
    }
    
    func state(_ state: PrimaryButtonConfig.State) -> PrimaryButton {
        var copy = self
        copy.config.state = state
        return copy
    }
    
    func onAction(_ onAction: @escaping () -> Void) -> PrimaryButton {
        var copy = self
        copy.onAction = onAction
        return copy
    }
    
}
