package rs.raf.rma.device_notifications

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry

class DeviceNotificationsPlugin :
    FlutterPlugin,
    ActivityAware,
    PluginRegistry.RequestPermissionsResultListener,
    NotificationsApi {
    private lateinit var context: Context
    private var activity: ActivityPluginBinding? = null
    private var waiting: ((Result<PermissionResult>) -> Unit)? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        NotificationsApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        NotificationsApi.setUp(binding.binaryMessenger, null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        activity?.removeRequestPermissionsResultListener(this)
        activity = null
    }

    override fun requestPermission(callback: (Result<PermissionResult>) -> Unit) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || hasPermission()) {
            callback(Result.success(if (enabled()) PermissionResult.GRANTED else PermissionResult.DENIED))
            return
        }
        val current = activity?.activity
        if (current == null) {
            callback(Result.success(PermissionResult.NOT_SUPPORTED))
            return
        }
        waiting?.invoke(Result.success(PermissionResult.DENIED))
        waiting = callback
        current.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val callback = waiting ?: return true
        waiting = null
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        callback(Result.success(if (granted) PermissionResult.GRANTED else PermissionResult.DENIED))
        return true
    }

    override fun show(message: NotificationMessage): ShowResult {
        if (!hasPermission() || !enabled()) return ShowResult.PERMISSION_MISSING
        val manager = context.getSystemService(NotificationManager::class.java) ?: return ShowResult.NOT_SUPPORTED
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: return ShowResult.NOT_SUPPORTED
        val open = Intent(Intent.ACTION_VIEW, Uri.parse(message.link)).setComponent(launch.component)
        val tap = PendingIntent.getActivity(
            context,
            message.id.hashCode(),
            open,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val notification = builder
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(message.title)
            .setContentText(message.body)
            .setStyle(Notification.BigTextStyle().bigText(message.body))
            .setContentIntent(tap)
            .setAutoCancel(true)
            .build()
        manager.notify(message.id.hashCode(), notification)
        return ShowResult.SHOWN
    }

    private fun hasPermission(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED

    private fun enabled(): Boolean =
        context.getSystemService(NotificationManager::class.java)?.areNotificationsEnabled() ?: false

    private companion object {
        const val REQUEST_CODE = 4104
        const val CHANNEL_ID = "adoption_requests"
        const val CHANNEL_NAME = "Zahtevi za udomljavanje"
    }
}
