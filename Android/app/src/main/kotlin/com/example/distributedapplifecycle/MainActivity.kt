package com.example.distributedapplifecycle

import android.app.Activity
import android.os.Bundle
import android.widget.ScrollView
import android.widget.TextView

/** The app's one screen: every lifecycle event the feature module's listeners heard. */
class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(
            ScrollView(this).apply {
                addView(TextView(this@MainActivity).apply { id = R.id.log })
            },
        )
    }

    override fun onResume() {
        super.onResume()
        findViewById<TextView>(R.id.log).text = ActivityLog.entries()
    }
}
