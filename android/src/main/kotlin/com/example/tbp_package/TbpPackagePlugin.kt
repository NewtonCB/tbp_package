package com.example.tbp_package

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class TbpPackagePlugin: FlutterPlugin, MethodCallHandler {
    private lateinit var context: Context
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private lateinit var eventSink: EventChannel.EventSink
    
    private var bluetoothAdapter: BluetoothAdapter? = null
    private var isDiscovering = false
    private var connectedDevice: BluetoothDevice? = null
    private var connectionStatus = "disconnected"
    
    private val discoveredDevices = mutableListOf<Map<String, Any>>()
    
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methodChannel = MethodChannel(binding.binaryMessenger, "tbp_package")
        methodChannel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(binding.binaryMessenger, "tbp_package_events")
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events!!
            }
            
            override fun onCancel(arguments: Any?) {
                // Handle cancellation
            }
        })
        
        initializeBluetooth()
    }
    
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }
    
    private fun initializeBluetooth() {
        val bluetoothManager = context.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        bluetoothAdapter = bluetoothManager.adapter
        
        if (bluetoothAdapter == null) {
            sendEvent("error", mapOf("message" to "Bluetooth not supported"))
            return
        }
        
        // Register for Bluetooth events
        val filter = IntentFilter().apply {
            addAction(BluetoothDevice.ACTION_FOUND)
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        context.registerReceiver(bluetoothReceiver, filter)
    }
    
    private val bluetoothReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                BluetoothDevice.ACTION_FOUND -> {
                    val device = intent.getParcelableExtra<BluetoothDevice>(BluetoothDevice.EXTRA_DEVICE)
                    device?.let { handleDeviceDiscovered(it) }
                }
                BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> {
                    isDiscovering = false
                    sendEvent("discovery_finished", mapOf("devices" to discoveredDevices))
                }
            }
        }
    }
    
    private fun handleDeviceDiscovered(device: BluetoothDevice) {
        // Only add printer devices (major device class 1536 = Imaging)
        if (device.bluetoothClass?.majorDeviceClass == 1536) {
            val deviceInfo = mapOf(
                "name" to (device.name ?: "Unknown"),
                "address" to device.address,
                "deviceClass" to (device.bluetoothClass?.majorDeviceClass ?: 0),
                "rssi" to 0,
                "isBonded" to (device.bondState == BluetoothDevice.BOND_BONDED),
                "isConnected" to false,
                "deviceType" to "printer"
            )
            
            discoveredDevices.add(deviceInfo)
            sendEvent("device_discovered", mapOf("device" to deviceInfo))
        }
    }
    
    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initBluetooth" -> {
                result.success(true)
            }
            "startDiscovery" -> {
                startDeviceDiscovery(result)
            }
            "stopDiscovery" -> {
                stopDeviceDiscovery(result)
            }
            "connect" -> {
                connectToDevice(call, result)
            }
            "disconnect" -> {
                disconnectFromDevice(result)
            }
            "sendData" -> {
                sendDataToDevice(call, result)
            }
            "getPrinterStatus" -> {
                getPrinterStatus(result)
            }
            "getConnectionStatus" -> {
                result.success(getConnectionStatusIndex())
            }
            else -> {
                result.notImplemented()
            }
        }
    }
    
    private fun startDeviceDiscovery(result: Result) {
        if (bluetoothAdapter?.isEnabled == true) {
            discoveredDevices.clear()
            isDiscovering = true
            
            if (bluetoothAdapter?.isDiscovering == true) {
                bluetoothAdapter?.cancelDiscovery()
            }
            
            val success = bluetoothAdapter?.startDiscovery() ?: false
            if (success) {
                result.success(true)
            } else {
                result.error("DISCOVERY_FAILED", "Failed to start discovery", null)
            }
        } else {
            result.error("BLUETOOTH_DISABLED", "Bluetooth is not enabled", null)
        }
    }
    
    private fun stopDeviceDiscovery(result: Result) {
        if (bluetoothAdapter?.isDiscovering == true) {
            bluetoothAdapter?.cancelDiscovery()
        }
        isDiscovering = false
        result.success(true)
    }
    
    private fun connectToDevice(call: MethodCall, result: Result) {
        val deviceAddress = call.argument<String>("address")
        if (deviceAddress == null) {
            result.error("INVALID_ARGUMENT", "Device address is required", null)
            return
        }
        
        val device = bluetoothAdapter?.getRemoteDevice(deviceAddress)
        if (device == null) {
            result.error("DEVICE_NOT_FOUND", "Device not found", null)
            return
        }
        
        connectedDevice = device
        connectionStatus = "connected"
        
        sendEvent("device_connected", mapOf(
            "device" to mapOf(
                "name" to (device.name ?: "Unknown"),
                "address" to device.address,
                "deviceClass" to (device.bluetoothClass?.majorDeviceClass ?: 0),
                "rssi" to 0,
                "isBonded" to (device.bondState == BluetoothDevice.BOND_BONDED),
                "isConnected" to true,
                "deviceType" to "printer"
            )
        ))
        
        result.success(true)
    }
    
    private fun disconnectFromDevice(result: Result) {
        connectedDevice = null
        connectionStatus = "disconnected"
        
        sendEvent("device_disconnected", mapOf("device" to null))
        result.success(true)
    }
    
    private fun sendDataToDevice(call: MethodCall, result: Result) {
        if (connectedDevice == null) {
            result.error("NOT_CONNECTED", "No device connected", null)
            return
        }
        
        val data = call.argument<ByteArray>("data")
        if (data == null) {
            result.error("INVALID_ARGUMENT", "Data is required", null)
            return
        }
        
        result.success(true)
    }
    
    private fun getPrinterStatus(result: Result) {
        if (connectedDevice == null) {
            result.error("NOT_CONNECTED", "No device connected", null)
            return
        }
        
        val status = mapOf(
            "status" to 0,
            "isPaperOut" to false,
            "isHeadUp" to false,
            "isRibbonOut" to false,
            "timestamp" to System.currentTimeMillis()
        )
        
        result.success(status)
    }
    
    private fun getConnectionStatusIndex(): Int {
        return when (connectionStatus) {
            "disconnected" -> 0
            "connecting" -> 1
            "connected" -> 2
            "failed" -> 3
            else -> 0
        }
    }
    
    private fun sendEvent(eventType: String, data: Map<String, Any>?) {
        try {
            val event = mapOf(
                "type" to eventType,
                "data" to data
            )
            eventSink.success(event)
        } catch (e: Exception) {
            // Handle event sink error
        }
    }
} 