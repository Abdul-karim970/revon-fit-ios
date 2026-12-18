package fit.revon.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/** Entry point used by Health Connect's privacy-policy link, even while signed out. */
class PermissionsRationaleActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val padding = (24 * resources.displayMetrics.density).toInt()
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(padding, padding, padding, padding)
        }
        content.addView(TextView(this).apply {
            text = getString(R.string.health_rationale_title)
            textSize = 24f
        })
        content.addView(TextView(this).apply {
            text = getString(R.string.health_rationale_body)
            textSize = 16f
            setPadding(0, padding, 0, padding)
        })
        content.addView(Button(this).apply {
            text = getString(R.string.health_privacy_policy)
            setOnClickListener {
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(getString(R.string.health_privacy_url))))
                } catch (_: ActivityNotFoundException) {
                    // The explanation above remains available without a browser.
                }
            }
        })
        setContentView(content)
    }
}
