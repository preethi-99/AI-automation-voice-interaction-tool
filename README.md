4.1. Introduction 
WhatsApp 
1.724 
0.216 
Voice assistants have revolutionized the way users communicate by introducing hands-free , 
natural language communication. Recent AI/LLM based voice calling applications  like Google 
Gemini, OpenAI’s ChatGPT, Microsoft Copilot, Meta voice assistants(Messenger , Instagram 
and Whatsapp ) are being used in day-to-day activities. In this project, the throughput, 
end-to-end latency and cpu utilization have been calculated. This is done by opening the 
application and having a conversation with it by the user itself. During this time, 
Wireshark/tcpdump  is run simultaneously to capture throughput. Applications like SoloX are 
used for cpu utilization and surrounding recording is used to calculate end-to-end latency. Here, 
the chances of the results being inconsistent because of the user’s speed in speaking, 
environment,etc. It also requires a lot of manual labour to speak every time and make sure that 
the tools of measurement are run every time.  
An automation tool is  developed  for a root-enabled Android application designed to automate 
the process of launching Google Gemini and injecting voice prompts for interaction. The goal of 
the project is to enable a seamless, hands-free AI conversation experience by  just clicking a 
single button to perform experiments . The main motivation is to bypass manual mic taps and 
simulate human voice queries without human intervention so that they are useful in accessibility 
contexts, personal productivity, or rapid prototyping of AI-driven workflows. 
It combines native Android development with root shell scripting and voice synthesis. This 
android application does not need a laptop or any traditional adb methods to perform automation. 
It can be run on any rooted device and overcomes challenges faced by emulator- based testing  
4.2 System Requirements 
● Android Studio - Language: Java, Gradle build system 
● A rooted phone -  Google Pixel 8a(in my case) , Magisk installed 
● Android OS Version above 10 
● Google Gemini 
● Android SDK with API (TTS, UI Components, Permissions) 
● Manual Debug Tools (Termux , Logcat in Android Studio) 
4.3 Methodology 
1. Root access and required permissions 
This approach integrates activities like system - level command execution, voice input 
synthesis and life-cycle monitoring entirely on the device. The Google  Pixel 8a was 
rooted by unlocking the bootloader and patching the init_boot.img using the Magisk app. 
The patched image was flashed via Fastboot, enabling root access which was verified 
using a root checker tool. It was  configured to grant superuser (su) access to the 
application automatically. 
2. Simple UI with a button in Android Studio 
A simple Android application with a single button called “Ask Gemini” was designed. It 
is programmed in such a way that when it is clicked, underlying automation is executed 
programmatically in response to the tap. 
3. Revoking mic interface 
A command is used to revoke the application’s mic using VOICE COMMAND . It is run 
inside the  
am start -a android.intent.action.VOICE_COMMAND 
4. Injection of Audio  
Android’s in-built TTS (TexttoSpeech) API is initialized where it vocalizes the desired 
question in text (eg. what is the capital of france?) . This method was used to eliminate 
dependency of the application on tools like  Termux  and also the issues that arise with 
the actual audio file injection. 
5. Monitoring of the mic activity responses 
dumpsys  is being used to keep track of the TTS session, if the TTS session is active and 
if there is response received, continues execution until TTS sessions no longer remain. 
dumpsys audio 
The TTS is invoked from the UI thread to maintain compatibility with Android's speech 
services. 
4.4 Implementation 
This is a lightweight and powerful application that automates  interaction with the Gemini voice 
assistant without relying on external systems like ADB or PCs. The project was implemented in 
Java using Android Studio, targeting API level 34+ and assuming a rooted device environment 
with Magisk for automatic superuser (SU) access. 
Initially, as an attempt to perform audio injection and perform automation from a single device, I 
installed the termux application in the phone. I created a file called gemini-auto.sh where I coded 
the commands to automate the process of interaction with Gemini. It worked in such a way that I 
gave a sample question in the script and when I executed it using  “./gemini-auto.sh” It opened 
the Gemini app, triggered the mic, read aloud the question and the Gemini responded all by 
itself. This gave an idea to implement using the actual android application which does not 
depend on termux or any external devices. 
1) A single Button labeled "Ask Gemini" was instantiated and set as the main content 
view. 
Instead of using an XML layout file, the UI was dynamically created in code to maintain 
simplicity: 
Button button = new Button(this); 
button.setText("Ask Gemini"); 
setContentView(button); 
2) Upon clicking the button, the application launches a new thread to avoid blocking the 
main UI. 
● Inside the thread, it first triggers the home screen using input keyevent 
KEYCODE_HOME to ensure a clean context. 
● Then, it executes am start -a android.intent.action.VOICE_COMMAND via root shell to 
invoke Gemini's microphone interface. 
This method avoids needing ADB over USB and makes the app portable and 
device-independent. 
3) Once the mic is active, the application uses the built-in TextToSpeech (TTS) engine to 
vocalize a question .. 
● TTS initialization is done during the onCreate() method. 
● The spoken text is directly emitted through the phone's speaker, and Gemini picks it up as 
input. 
tts.speak("What is the capital of France?", TextToSpeech.QUEUE_FLUSH, null, null); 
4) To detect when Gemini has finished responding, the app monitors the device's audio 
state: 
● It executes dumpsys audio in a loop. 
● The response is parsed to check for any active TTS streams. 
● Once no TTS indicators are present, the loop terminates, confirming Gemini has 
completed its output. 
if (!audioDump.toLowerCase().contains("tts")) { 
break; 
} 
5) To avoid memory leaks, the application ensures that: 
● The TTS engine is shut down in onDestroy(). 
● All background threads are wrapped with exception handling. 
if (tts != null) { 
tts.shutdown(); 
} 
4.5 Limitations 
● The automation process does not support direct audio injection into the AI calling 
component of the application. 
● The implementation of the automation process followed for Google’s Gemini might not 
be suitable for all the applications in the project. 
4.6 Future Work 
● The automation process is expected to be extended to the other applications in the project 
like ChatGPT, Copilot, Whatsapp, Messenger, Instagram. 
● During the automation process, SoloX can be used for CPU utilization and 
Wireshark/tcpdump(for android) can be used for network analysis. 
● The possibilities of the methods of direct audio injection , other than TTS, could be 
explored. 
4.7 Conclusion 
This project showcases the automated tool using light -weight stand-alone Android application in 
a rooted mobile phone for Google’s Gemini. It is done without the use of ADB or any external 
devices. By utilizing root access, the app is able to execute shell commands directly on the 
device to simulate user actions such as returning to the home screen and launching the voice 
assistant. It also uses Android’s built-in TextToSpeech engine to deliver pre-defined prompts, 
allowing for seamless communication with the assistant and makes it more accessible for 
practical, real-world use cases.
