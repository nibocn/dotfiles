import AppKit
import Foundation

// 通过 AppKit (NSApplication.effectiveAppearance KVO) + DistributedNotificationCenter (.deliverImmediately)
// 双通道实时监听 macOS 系统明暗外观变化，并在变化瞬间触发目标脚本。

final class AppearanceWatcher: NSObject {
  private let commandPath: String
  private let commandArgs: [String]
  private let queue = DispatchQueue(label: "com.richard.auto-switch-theme.watcher")
  private var appearanceObservation: NSKeyValueObservation?
  private var debounceWorkItem: DispatchWorkItem?
  private var isRunning = false
  private var pendingRun = false

  init(commandPath: String, commandArgs: [String]) {
    self.commandPath = commandPath
    self.commandArgs = commandArgs
    super.init()
  }

  func start() {
    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)

    // 通道 1：AppKit 官方外观变化 KVO（与原生 App 相同通道，覆盖手动切换与自动模式）
    appearanceObservation = app.observe(\.effectiveAppearance, options: [.new]) { [weak self] _, _ in
      self?.scheduleTrigger()
    }

    // 通道 2：分布式通知（显式指定 deliverImmediately，确保后台无窗口进程即时收到）
    DistributedNotificationCenter.default().addObserver(
      self,
      selector: #selector(handleThemeChange(_:)),
      name: Notification.Name("AppleInterfaceThemeChangedNotification"),
      object: nil,
      suspensionBehavior: .deliverImmediately
    )

    // 启动时立即同步一次，覆盖登录自启或进程重启前发生的外观变化
    triggerNow()

    app.run()
  }

  @objc private func handleThemeChange(_ notification: Notification) {
    scheduleTrigger()
  }

  private func scheduleTrigger() {
    queue.async { [weak self] in
      guard let self else { return }
      self.debounceWorkItem?.cancel()
      let item = DispatchWorkItem { [weak self] in
        self?.triggerLocked()
      }
      self.debounceWorkItem = item
      // 50ms 微防抖，合并双通道同时到达的通知，肉眼无感知
      self.queue.asyncAfter(deadline: .now() + .milliseconds(50), execute: item)
    }
  }

  private func triggerNow() {
    queue.async { [weak self] in
      self?.triggerLocked()
    }
  }

  private func triggerLocked() {
    if isRunning {
      pendingRun = true
      return
    }
    runCommandLocked()
  }

  private func runCommandLocked() {
    isRunning = true

    let process = Process()
    process.executableURL = URL(fileURLWithPath: commandPath)
    process.arguments = commandArgs
    process.standardOutput = FileHandle.standardOutput
    process.standardError = FileHandle.standardError

    process.terminationHandler = { [weak self] _ in
      guard let self else { return }
      self.queue.async {
        self.isRunning = false
        if self.pendingRun {
          self.pendingRun = false
          self.runCommandLocked()
        }
      }
    }

    do {
      try process.run()
    } catch {
      let msg = "appearance-watcher: 执行失败 (\(commandPath)): \(error)\n"
      if let data = msg.data(using: .utf8) {
        FileHandle.standardError.write(data)
      }
      isRunning = false
      pendingRun = false
    }
  }
}

let args = CommandLine.arguments
guard args.count >= 2 else {
  let usage = "用法: \(args.first ?? "appearance-watcher") <script-path> [args...]\n"
  if let data = usage.data(using: .utf8) {
    FileHandle.standardError.write(data)
  }
  exit(1)
}

let watcher = AppearanceWatcher(
  commandPath: args[1],
  commandArgs: Array(args.dropFirst(2))
)
watcher.start()
