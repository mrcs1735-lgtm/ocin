package com.melfa.app_melfa

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), SensorEventListener {
    private var sensorManager: SensorManager? = null
    private var accelerometer: Sensor? = null
    private var channel: MethodChannel? = null
    private var listening = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        accelerometer = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.melfa.app_melfa/parallax"
        ).also { ch ->
            ch.setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        startSensor()
                        result.success(true)
                    }
                    "stop" -> {
                        stopSensor()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun startSensor() {
        val manager = sensorManager ?: return
        val sensor = accelerometer ?: return
        if (listening) return
        manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
        listening = true
    }

    private fun stopSensor() {
        if (!listening) return
        sensorManager?.unregisterListener(this)
        listening = false
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type != Sensor.TYPE_ACCELEROMETER) return
        val values = event.values
        channel?.invokeMethod(
            "tilt",
            listOf(values[0].toDouble(), values[1].toDouble(), values[2].toDouble())
        )
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDestroy() {
        stopSensor()
        super.onDestroy()
    }
}
