package com.example.conducteur

import android.animation.ValueAnimator
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

class MainActivity : ComponentActivity() {
    private lateinit var pool: SoundPool
    private var whistle = 0
    private var playing = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val clear = android.graphics.Color.TRANSPARENT
        enableEdgeToEdge(SystemBarStyle.light(clear, clear), SystemBarStyle.light(clear, clear))
        volumeControlStream = AudioManager.STREAM_MUSIC
        val use = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()
        pool = SoundPool.Builder().setAudioAttributes(use).build()
        whistle = pool.load(this, R.raw.whistle, 1)
        setContent { Screen(::blow) }
    }

    override fun onDestroy() {
        pool.release()
        super.onDestroy()
    }

    private fun blow() {
        pool.stop(playing)
        playing = pool.play(whistle, 1f, 1f, 1, 0, 1f)
    }
}

@Composable
private fun Screen(blow: () -> Unit) {
    var now by remember { mutableLongStateOf(System.nanoTime()) }
    var blownAt by remember { mutableLongStateOf(now - 60_000_000_000) }
    var doorsBefore by remember { mutableDoubleStateOf(0.0) }
    val still = remember { !ValueAnimator.areAnimatorsEnabled() }
    val haptic = LocalHapticFeedback.current
    fun pose() = Pose((now - blownAt) / 1e9, if (still) 1.0 else now / 1e9 % 3600, doorsBefore)

    LaunchedEffect(Unit) { while (true) withFrameNanos { now = it } }
    Box(
        Modifier.fillMaxSize().clickable(null, null, onClickLabel = stringResource(R.string.blow), role = Role.Button) {
            blow()
            haptic.performHapticFeedback(HapticFeedbackType.LongPress)
            doorsBefore = pose().doors
            blownAt = now
        },
    ) {
        Canvas(Modifier.fillMaxSize()) { drawScene(Pen(this), pose()) }
        BasicText(
            stringResource(R.string.hint),
            Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(bottom = 4.dp),
            style = TextStyle(Color(0xFF0B1F4B), 17.sp, FontWeight.SemiBold),
        )
    }
}
