import AppKit
import SwiftUI
import UsageBarCore

// 펼침 화면을 감싼 메뉴 막대 창의 높이를 내용 높이에 맞춘다.
// MenuBarExtra(.window) 창은 닫혀 있는 동안 내용이 줄면(세션 줄이 빠지는 등) 높이를 다시 맞추지 않아서,
// 다음에 열 때 "새로 읽기, 종료" 줄 아래에 빈 띠가 남았다(할 일 176).
// 내용 높이가 바뀔 때와 창이 다시 열릴 때 직접 맞춘다
extension View {
    func fitsMenuBarWindow() -> some View {
        modifier(WindowFitModifier())
    }
}

// 명령줄 도구만으로는 @State 매크로가 빌드되지 않아서, 다른 화면(PressState)처럼 ObservableObject 로 둔다
private final class MeasuredHeight: ObservableObject {
    @Published var value: CGFloat = 0
}

private struct WindowFitModifier: ViewModifier {
    @StateObject private var height = MeasuredHeight()

    func body(content: Content) -> some View {
        content
            .background(GeometryReader { proxy in
                Color.clear
                    .onAppear { height.value = proxy.size.height }
                    .onChange(of: proxy.size.height) { _, new in height.value = new }
            })
            .background(WindowFitter(height: height.value))
    }
}

private struct WindowFitter: NSViewRepresentable {
    var height: CGFloat

    // UsageBarCore 에도 Context(대화 크기) 타입이 있어서 SwiftUI 쪽 이름을 Self.Context 로 적는다
    func makeNSView(context: Self.Context) -> FitView { FitView() }

    func updateNSView(_ view: FitView, context: Self.Context) {
        view.height = height
        view.fit()
    }

    final class FitView: NSView {
        var height: CGFloat = 0
        private var observers: [NSObjectProtocol] = []

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observers.forEach(NotificationCenter.default.removeObserver)
            observers = []
            guard let window else { return }
            // 창을 다시 열 때(앞으로 나오거나 화면에 보이게 될 때) 그동안 바뀐 높이를 맞춘다
            for name in [NSWindow.didBecomeKeyNotification, NSWindow.didChangeOcclusionStateNotification] {
                observers.append(NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                    self?.fit()
                })
            }
            fit()
        }

        func fit() {
            guard let window, let frame = fittedWindowFrame(window.frame, contentHeight: height) else { return }
            window.setFrame(frame, display: true)
        }

        deinit { observers.forEach(NotificationCenter.default.removeObserver) }
    }
}
