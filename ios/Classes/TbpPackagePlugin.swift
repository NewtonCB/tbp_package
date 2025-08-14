import Flutter
import UIKit

public class TbpPackagePlugin: NSObject, FlutterPlugin {
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "tbp_package", binaryMessenger: registrar.messenger())
        let instance = TbpPackagePlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // For now, just return success for all methods
        // This allows us to test the package structure without native implementation
        result(true)
    }
}
