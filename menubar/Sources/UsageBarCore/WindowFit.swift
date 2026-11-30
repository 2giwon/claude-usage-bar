import CoreGraphics

// 펼침 창(메뉴 막대 창)을 내용 높이에 맞춘 새 위치를 돌려준다. 바꿀 필요가 없으면 nil.
// 창이 닫혀 있는 동안 세션 줄이 빠지면 SwiftUI 가 창 높이를 다시 맞추지 않아서,
// 다음에 열 때 아래에 빈 띠가 남았다(할 일 176, 2026-11-30 확인: 창 817pt, 내용 710pt).
// AppKit 좌표는 y 가 창의 아래쪽 끝이다. 메뉴 막대에 붙은 위쪽 끝(maxY)은 그대로 두고 아래쪽만 움직인다
public func fittedWindowFrame(_ frame: CGRect, contentHeight: CGFloat) -> CGRect? {
    // 0 이하는 아직 재지 못한 값이다. 1pt 보다 작은 차이는 반올림 차이라 건드리지 않는다(창이 떨리지 않게)
    guard contentHeight > 0, abs(frame.height - contentHeight) >= 1 else { return nil }
    return CGRect(x: frame.minX, y: frame.maxY - contentHeight, width: frame.width, height: contentHeight)
}
