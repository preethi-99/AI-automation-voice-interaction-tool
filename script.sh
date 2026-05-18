#!/bin/bash

# Path to your ADB executable
ADB="adb"

# Function to launch Google Gemini
launch_gemini() {
    echo "Launching Google Gemini (Assistant)..."
    
    # Launch Google app with Assistant activity
    $ADB shell "am start -n com.google.android.googlequicksearchbox/com.google.android.apps.search.assistant.surfaces.voice.robin.main.MainActivity"
    
    # Wait for app to fully load
    sleep 5
    
    # Check if the app is in foreground
    current_app=$($ADB shell "dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'")
    if ! echo "$current_app" | grep -q "googlequicksearchbox"; then
        echo "Failed to launch Google Assistant/Gemini. Please launch it manually."
        return 1
    fi
    
    echo "Google Assistant/Gemini is in foreground"
    
    # For the Google Assistant, we might not need to tap the mic button as it may already be in listening mode
    # but we'll include code to tap it if needed
    
    # Get the screen dimensions
    size=$($ADB shell "wm size" | grep -o "[0-9]*x[0-9]*")
    width=$(echo $size | cut -d'x' -f1)
    height=$(echo $size | cut -d'x' -f2)
    
    # Calculate approximate position of microphone button (if needed)
    mic_x=$(( width / 2 ))
    mic_y=$(( height * 9 / 10 ))  # 90% down from the top
    
    # Check if we need to activate the microphone
    is_listening=$($ADB shell "dumpsys audio | grep -c 'STREAM_RECORD'")
    if [ $is_listening -eq 0 ]; then
        echo "Activating microphone..."
        $ADB shell "input tap $mic_x $mic_y"
        sleep 2
    else
        echo "Microphone already active"
    fi
    
    echo "Ready for voice input"
    return 0
}

# Function to launch Google Assistant/Gemini
launch_assistant() {
    echo "Launching Google Assistant..."
    
    # Instead of trying to launch the specific activity, use the assistant intent
    $ADB shell "input keyevent KEYCODE_ASSIST"
    # Alternatively, long press home button
    # $ADB shell "input keyevent --longpress KEYCODE_HOME"
    
    # Wait for assistant to fully load
    sleep 5
    
    # Check if the assistant is in foreground
    current_app=$($ADB shell "dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'")
    echo "Current app: $current_app"
    
    if ! echo "$current_app" | grep -q "googlequicksearchbox"; then
        echo "Warning: Assistant may not be in foreground. Proceeding anyway..."
    else
        echo "Google Assistant is in foreground"
    fi
    
    # Give it a moment to be ready
    sleep 2
    
    return 0
}


# Function to inject audio from a file
inject_audio() {
    local audio_file=$1
    echo "Injecting question from: $audio_file"
    
    # Push the audio file to the emulator
    $ADB push "$audio_file" /sdcard/question.m4a
    
    # Use Android's media player to play the audio
    $ADB shell "am start -a android.intent.action.VIEW -d file:///sdcard/question.m4a -t audio/mp4"
    
    # Wait for the audio to finish playing (estimate based on file duration)
    duration=$($ADB shell "dumpsys media_session | grep -A 1 'state=PlaybackState' | grep -o 'duration=[0-9]*' | cut -d= -f2")
    if [ -z "$duration" ]; then
        # If we can't get the duration, wait a default amount of time
        sleep 10
    else
        # Convert milliseconds to seconds and add a small buffer
        duration_sec=$(( (duration / 1000) + 2 ))
        echo "Audio duration: $duration_sec seconds"
        sleep $duration_sec
    fi
    
    # Stop the media player
    $ADB shell "input keyevent KEYCODE_MEDIA_STOP"
    
    echo "Question sent, waiting for response..."
    
    # Monitor for speech recognition activity
    monitor_response
}

# Function to click on the text input field
click_input_field() {
    echo "Clicking on the text input field..."
    
    # Get screen dimensions
    size=$($ADB shell "wm size" | grep -o "[0-9]*x[0-9]*")
    width=$(echo $size | cut -d'x' -f1)
    height=$(echo $size | cut -d'x' -f2)
    
    # Calculate position of the text input field (usually at bottom center)
    input_x=$(( width / 2 ))
    input_y=$(( height * 85 / 100 ))  # 85% down from the top
    
    # Click on the input field
    $ADB shell "input tap $input_x $input_y"
    
    # Wait a moment
    sleep 1
}

# Function to inject a question
ask_question() {
    local question=$1
    echo "Asking question: $question"
    
    # Type the text using ADB input text
    # Replace special characters and spaces
    question_for_adb=$(echo "$question" | sed 's/ /%s/g' | sed 's/\?/%?/g' | sed "s/'/%'/g")
    $ADB shell "input text '$question_for_adb'"
    
    # Press enter to submit the question
    $ADB shell "input keyevent KEYCODE_ENTER"
    
    echo "Question sent, waiting for response..."
    
    # Monitor for response
    monitor_response
}

# Function to monitor for speech recognition and response
monitor_response() {
    # Wait a moment for the chatbot to process
    sleep 3
    
    # Check if there's an active audio recording session
    speaking=0
    response_complete=0
    silence_count=0
    
    # Loop to check for when the response is complete
    while [ $response_complete -eq 0 ]; do
        # Check if the chatbot is generating a response
        is_active=$($ADB shell "dumpsys activity | grep -c 'mResumedActivity'")
        
        if [ $is_active -gt 0 ]; then
            # Check for TTS (Text-to-Speech) activity
            tts_active=$($ADB shell "dumpsys audio | grep -c 'STREAM_TTS'")
            
            if [ $tts_active -gt 0 ]; then
                if [ $speaking -eq 0 ]; then
                    echo "Response started..."
                    speaking=1
                fi
                silence_count=0
            else
                if [ $speaking -eq 1 ]; then
                    silence_count=$((silence_count + 1))
                    if [ $silence_count -gt 4 ]; then
                        echo "Response complete"
                        response_complete=1
                    fi
                fi
            fi
        else
            # If app lost focus, assume response is complete
            echo "App lost focus...."
            #response_complete=1
        fi
        
        sleep 1
    done
}


# Main script
echo "ADB Voice Interaction Script for Google Gemini"
echo "--------------------------------------------"

# Initialize variables
first_question=true

# Check if ADB is running and emulator is connected
$ADB devices | grep emulator > /dev/null
if [ $? -ne 0 ]; then
    echo "No emulator detected. Please make sure the Android emulator is running."
    exit 1
fi

# go home
echo "Go home"
adb shell input keyevent KEYCODE_HOME
sleep 2 

# start gemini
#launch_gemini
#launch_assistant
echo "Click on icon coordinates..."
adb shell input tap 980 580
sleep 2 

# click on input 
#click_input_field
adb shell input tap 550 2150
sleep 2 

# ask question via text
ask_question "how much is 10 + 10?"
monitor_response
exit -1 

# Process each audio file provided as an argument
for audio_file in "$@"; do
    if [ -f "$audio_file" ]; then
        inject_audio "$audio_file"
        # Wait between questions
        sleep 5
    else
        echo "File not found: $audio_file"
    fi
done

echo "All questions processed."