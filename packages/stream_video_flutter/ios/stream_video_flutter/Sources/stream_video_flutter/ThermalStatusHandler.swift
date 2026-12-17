import Flutter
import Foundation

/// Reports the device's thermal state to Dart, as the name of a
/// `DeviceThermalStatus` value.
final class ThermalStatusHandler: NSObject, FlutterStreamHandler {
    static let methodChannelName = "stream_video_flutter/thermal"
    static let eventChannelName = "stream_video_flutter/thermal/events"

    private var sink: FlutterEventSink?

    static func register(with messenger: FlutterBinaryMessenger) {
        let handler = ThermalStatusHandler()

        let methodChannel = FlutterMethodChannel(
            name: methodChannelName, binaryMessenger: messenger)
        methodChannel.setMethodCallHandler { call, result in
            switch call.method {
            case "getThermalStatus":
                result(thermalStatusName(ProcessInfo.processInfo.thermalState))
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        let eventChannel = FlutterEventChannel(
            name: eventChannelName, binaryMessenger: messenger)
        eventChannel.setStreamHandler(handler)
    }

    func onListen(
        withArguments arguments: Any?,
        eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        sink = events
        if let name = Self.thermalStatusName(ProcessInfo.processInfo.thermalState) {
            events(name)
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(thermalStateDidChange),
            name: ProcessInfo.thermalStateDidChangeNotification,
            object: nil)
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        NotificationCenter.default.removeObserver(
            self,
            name: ProcessInfo.thermalStateDidChangeNotification,
            object: nil)
        sink = nil
        return nil
    }

    // Posted on any thread; the event sink has to be used on the main thread.
    @objc private func thermalStateDidChange() {
        let name = ThermalStatusHandler.thermalStatusName(
            ProcessInfo.processInfo.thermalState)
        DispatchQueue.main.async { [weak self] in
            guard let name, let sink = self?.sink else { return }
            sink(name)
        }
    }

    /// The name of the `DeviceThermalStatus` for a thermal state, or nil for a
    /// state this version doesn't know.
    static func thermalStatusName(_ state: ProcessInfo.ThermalState) -> String? {
        switch state {
        case .nominal: return "none"
        case .fair: return "light"
        case .serious: return "severe"
        case .critical: return "critical"
        @unknown default: return nil
        }
    }
}
