package net.timej.worldtime

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Enable edge-to-edge display for Android 15+ compatibility
        // Must be called before super.onCreate()
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }
}
