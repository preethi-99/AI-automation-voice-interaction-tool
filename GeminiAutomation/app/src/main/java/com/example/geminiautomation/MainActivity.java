package com.example.geminiautomation;

import android.Manifest;
import android.media.AudioManager;
import android.os.Bundle;
import android.os.Handler;
import android.speech.tts.TextToSpeech;
import android.view.View;
import android.widget.Button;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;

import java.util.Locale;

public class MainActivity extends AppCompatActivity {

    private TextToSpeech tts;
    private final Handler handler = new Handler();
    private final String question = "What is the capital of France?";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        ActivityCompat.requestPermissions(this, new String[]{Manifest.permission.RECORD_AUDIO}, 1);

        Button btnStartGemini = findViewById(R.id.btnStartGemini);
        btnStartGemini.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                launchGeminiWithVoice();
            }
        });
    }

    private void launchGeminiWithVoice() {
        try {
            // Launch Google Assistant / Gemini in voice command mode
            Process suLaunch = Runtime.getRuntime().exec(new String[]{"su", "-c",
                    "am start -a android.intent.action.VOICE_COMMAND"});
            suLaunch.waitFor();

            // Wait a moment for Gemini to fully launch
            handler.postDelayed(() -> speakWithTTS(question), 3000);

        } catch (Exception e) {
            Toast.makeText(this, "Failed to launch Gemini", Toast.LENGTH_SHORT).show();
            e.printStackTrace();
        }
    }

    private void speakWithTTS(String text) {
        tts = new TextToSpeech(this, status -> {
            if (status == TextToSpeech.SUCCESS) {
                tts.setLanguage(Locale.US);
                tts.setSpeechRate(0.8f);
                tts.setPitch(1.1f);

                // Boost volume just before speaking
                AudioManager audioManager = (AudioManager) getSystemService(AUDIO_SERVICE);
                audioManager.setStreamVolume(AudioManager.STREAM_MUSIC,
                        audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC), 0);

                tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "GEMINI_TTS_ID");
            }
        });
    }

    @Override
    protected void onDestroy() {
        if (tts != null) {
            tts.stop();
            tts.shutdown();
        }
        super.onDestroy();
    }
}
