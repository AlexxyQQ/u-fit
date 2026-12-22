package com.aayus.ultima_companion

import android.app.Activity
import android.content.Context
import android.content.Intent
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.TotalCaloriesBurnedRecord
import androidx.health.connect.client.records.metadata.Device
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.units.Energy
import androidx.health.connect.client.units.Length
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference
import java.time.Instant
import java.time.ZoneId
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

object HealthConnectBridge {
    private const val CHANNEL_NAME = "ultima_companion/health_sync"
    private const val REQUEST_CODE_PERMISSIONS = 9421

    private val requiredPermissions: Set<String> = setOf(
        HealthPermission.getReadPermission(StepsRecord::class),
        HealthPermission.getWritePermission(StepsRecord::class),
        HealthPermission.getWritePermission(TotalCaloriesBurnedRecord::class),
        HealthPermission.getWritePermission(DistanceRecord::class),
        HealthPermission.getWritePermission(HeartRateRecord::class),
        HealthPermission.getWritePermission(SleepSessionRecord::class),
    )

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var activityRef: WeakReference<Activity>? = null
    private var pendingConnectResult: MethodChannel.Result? = null

    fun attachActivity(activity: Activity) {
        activityRef = WeakReference(activity)
    }

    fun detachActivity(activity: Activity) {
        if (activityRef?.get() === activity) {
            activityRef = null
        }
    }

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "isHealthConnectAvailable" -> result.success(isAvailable(context))
                "connectHealthConnect" -> connect(context, result)
                "syncHealthConnect" -> {
                    @Suppress("UNCHECKED_CAST")
                    val days = (call.argument<List<Map<String, Any?>>>("days")).orEmpty()
                    sync(context, days, result)
                }
                "disconnectHealthConnect" -> result.success(null)
                else -> result.notImplemented()
            }
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE_PERMISSIONS) {
            return false
        }
        val callback = pendingConnectResult ?: return true
        pendingConnectResult = null
        val granted = PermissionController.createRequestPermissionResultContract()
            .parseResult(resultCode, data)
        callback.success(granted.containsAll(requiredPermissions))
        return true
    }

    private fun isAvailable(context: Context): Boolean =
        HealthConnectClient.getSdkStatus(context) == HealthConnectClient.SDK_AVAILABLE

    private fun connect(context: Context, result: MethodChannel.Result) {
        if (!isAvailable(context)) {
            result.error("unavailable", "Health Connect is not available on this device.", null)
            return
        }
        scope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(context)
                val granted = withContext(Dispatchers.IO) {
                    client.permissionController.getGrantedPermissions()
                }
                if (granted.containsAll(requiredPermissions)) {
                    result.success(true)
                    return@launch
                }
                val activity = activityRef?.get()
                if (activity == null) {
                    result.error("no_activity", "No active Activity to request permissions.", null)
                    return@launch
                }
                pendingConnectResult?.error("cancelled", "Replaced by a newer request.", null)
                pendingConnectResult = result
                val intent = PermissionController.createRequestPermissionResultContract()
                    .createIntent(activity, requiredPermissions)
                @Suppress("DEPRECATION")
                activity.startActivityForResult(intent, REQUEST_CODE_PERMISSIONS)
            } catch (e: Exception) {
                pendingConnectResult = null
                result.error("health_connect_error", e.message ?: e.javaClass.simpleName, null)
            }
        }
    }

    private fun sync(
        context: Context,
        days: List<Map<String, Any?>>,
        result: MethodChannel.Result,
    ) {
        if (!isAvailable(context)) {
            result.error("unavailable", "Health Connect is not available on this device.", null)
            return
        }
        scope.launch {
            try {
                val client = HealthConnectClient.getOrCreate(context)
                val records = withContext(Dispatchers.Default) { buildRecords(days) }
                if (records.isNotEmpty()) {
                    withContext(Dispatchers.IO) {
                        client.insertRecords(records)
                    }
                }
                result.success(days.size)
            } catch (e: Exception) {
                result.error("health_connect_sync", e.message ?: e.javaClass.simpleName, null)
            }
        }
    }

    private fun buildRecords(days: List<Map<String, Any?>>): List<Record> {
        val records = mutableListOf<Record>()
        val zone = ZoneId.systemDefault()
        val metadata = Metadata.autoRecorded(device = Device(type = Device.TYPE_WATCH))

        for (day in days) {
            val dateEpochMs = (day["dateEpochMs"] as? Number)?.toLong() ?: continue
            val dayStart = Instant.ofEpochMilli(dateEpochMs)
            val dayEnd = dayStart.plusSeconds(86_399)
            val startOffset = zone.rules.getOffset(dayStart)
            val endOffset = zone.rules.getOffset(dayEnd)

            val steps = (day["steps"] as? Number)?.toLong()
            if (steps != null && steps > 0) {
                records.add(
                    StepsRecord(
                        count = steps,
                        startTime = dayStart,
                        startZoneOffset = startOffset,
                        endTime = dayEnd,
                        endZoneOffset = endOffset,
                        metadata = metadata,
                    ),
                )
            }

            val calories = (day["calories"] as? Number)?.toDouble()
            if (calories != null && calories > 0) {
                records.add(
                    TotalCaloriesBurnedRecord(
                        energy = Energy.kilocalories(calories),
                        startTime = dayStart,
                        startZoneOffset = startOffset,
                        endTime = dayEnd,
                        endZoneOffset = endOffset,
                        metadata = metadata,
                    ),
                )
            }

            val distanceMeters = (day["distanceMeters"] as? Number)?.toDouble()
            if (distanceMeters != null && distanceMeters > 0) {
                records.add(
                    DistanceRecord(
                        distance = Length.meters(distanceMeters),
                        startTime = dayStart,
                        startZoneOffset = startOffset,
                        endTime = dayEnd,
                        endZoneOffset = endOffset,
                        metadata = metadata,
                    ),
                )
            }

            @Suppress("UNCHECKED_CAST")
            val heartRaw = day["heartSamples"] as? List<Map<String, Any?>>
            if (!heartRaw.isNullOrEmpty()) {
                val samples = heartRaw.mapNotNull { entry ->
                    val epochMs = (entry["epochMs"] as? Number)?.toLong()
                    val bpm = (entry["bpm"] as? Number)?.toLong()
                    if (epochMs != null && bpm != null && bpm > 0) {
                        HeartRateRecord.Sample(
                            time = Instant.ofEpochMilli(epochMs),
                            beatsPerMinute = bpm,
                        )
                    } else {
                        null
                    }
                }.sortedBy { it.time }

                if (samples.isNotEmpty()) {
                    val firstTime = samples.first().time
                    val lastTime = samples.last().time.let {
                        if (it.isAfter(firstTime)) it else firstTime.plusSeconds(1)
                    }
                    records.add(
                        HeartRateRecord(
                            startTime = firstTime,
                            startZoneOffset = zone.rules.getOffset(firstTime),
                            endTime = lastTime,
                            endZoneOffset = zone.rules.getOffset(lastTime),
                            samples = samples,
                            metadata = metadata,
                        ),
                    )
                }
            }

            val sleepStartMs = (day["sleepStartEpochMs"] as? Number)?.toLong()
            val sleepEndMs = (day["sleepEndEpochMs"] as? Number)?.toLong()
            if (sleepStartMs != null && sleepEndMs != null && sleepEndMs > sleepStartMs) {
                val sleepStart = Instant.ofEpochMilli(sleepStartMs)
                val sleepEnd = Instant.ofEpochMilli(sleepEndMs)
                val stages = buildSleepStages(
                    start = sleepStart,
                    end = sleepEnd,
                    deepMinutes = (day["deepMinutes"] as? Number)?.toLong() ?: 0L,
                    lightMinutes = (day["lightMinutes"] as? Number)?.toLong() ?: 0L,
                    remMinutes = (day["remMinutes"] as? Number)?.toLong() ?: 0L,
                    awakeMinutes = (day["awakeMinutes"] as? Number)?.toLong() ?: 0L,
                )
                records.add(
                    SleepSessionRecord(
                        startTime = sleepStart,
                        startZoneOffset = zone.rules.getOffset(sleepStart),
                        endTime = sleepEnd,
                        endZoneOffset = zone.rules.getOffset(sleepEnd),
                        stages = stages,
                        metadata = metadata,
                    ),
                )
            }
        }
        return records
    }

    private fun buildSleepStages(
        start: Instant,
        end: Instant,
        deepMinutes: Long,
        lightMinutes: Long,
        remMinutes: Long,
        awakeMinutes: Long,
    ): List<SleepSessionRecord.Stage> {
        val stages = mutableListOf<SleepSessionRecord.Stage>()
        var cursor = start
        val chunks = listOf(
            deepMinutes to SleepSessionRecord.STAGE_TYPE_DEEP,
            lightMinutes to SleepSessionRecord.STAGE_TYPE_LIGHT,
            remMinutes to SleepSessionRecord.STAGE_TYPE_REM,
            awakeMinutes to SleepSessionRecord.STAGE_TYPE_AWAKE,
        )
        for ((minutes, stageType) in chunks) {
            if (minutes <= 0 || !cursor.isBefore(end)) {
                continue
            }
            val next = cursor.plusSeconds(minutes * 60).let {
                if (it.isAfter(end)) end else it
            }
            if (next.isAfter(cursor)) {
                stages.add(
                    SleepSessionRecord.Stage(
                        startTime = cursor,
                        endTime = next,
                        stage = stageType,
                    ),
                )
                cursor = next
            }
        }
        return stages
    }
}
