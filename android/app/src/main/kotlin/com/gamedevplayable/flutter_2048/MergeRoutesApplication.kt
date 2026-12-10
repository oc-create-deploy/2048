package com.gamedevplayable.ttte

import android.app.Application
import android.util.Log
import com.independent.attribution.AttributionSDK
import org.json.JSONObject
import java.util.UUID

/** One Android-only Proappic owner. Network work and retries stay off the UI thread. */
class MergeRoutesApplication : Application() {
    private var attribution: AttributionSDK? = null

    override fun onCreate() {
        super.onCreate()
        val appId = getString(R.string.proappic_app_id)
        val sdkKey = getString(R.string.proappic_sdk_key)
        if (appId.isBlank() || sdkKey.isBlank()) return
        try {
            attribution = AttributionSDK(this, "https://api.proappic.com", sdkKey, appId,
                object : AttributionSDK.Listener {
                    override fun onAttribution(data: JSONObject) {
                        if (BuildConfig.DEBUG) Log.i("Proappic", "Attribution receipt received")
                    }
                    override fun onError(status: Int) {
                        if (BuildConfig.DEBUG) Log.w("Proappic", "SDK delivery status: $status")
                    }
                }).also { sdk ->
                    sdk.start()
                    // The SDK durably queues this stable event ID until server acknowledgement.
                    sdk.logEvent("app_open", UUID.randomUUID().toString(),
                        JSONObject().put("platform", "android"))
                }
        } catch (_: Exception) {
            // Measurement must never prevent the game from starting; never print credentials.
            if (BuildConfig.DEBUG) Log.w("Proappic", "SDK initialization failed")
        }
    }
}
