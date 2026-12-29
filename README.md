# Eye Light

Flutter app for blind people. The camera recognizes what is in front of the phone and the app says it out loud.

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B) ![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)

## What it does

- **Object recognition**: labels the camera image or a photo from the gallery and speaks the result.
- **Fingerprint login**: after the account is created, the app opens with a fingerprint and no typing.
- **Sign up by voice**: every field has a microphone. The app reads the field name or its value back when it is touched.
- **Voice recorder**: one large button starts and stops the recording, a second tap area plays it.

The account is created once by a person who helps the user. After that the user only needs the fingerprint.

## How it works

```
camera image ──> ML Kit image labeling ──> list of labels ──> text to speech
                 (object_labeler.tflite)
```

Recognition runs on the phone with a TensorFlow Lite model of about 630 labels, so it works without internet. While one image is processed the following images are skipped, which keeps the preview fluid on slow phones.

| Part | Package |
|---|---|
| Recognition | `google_mlkit_image_labeling` |
| Camera | `camera`, `image_picker` |
| Speech | `speech_to_text`, `text_to_speech` |
| Login | `local_auth`, `firebase_auth` |
| Recorder | `audio_waveforms` |
| State | `provider`, `get_it` |

```
lib/
  data/firebase/   account calls
  provider/        login, speech and recording logic
  resources/       colors, fonts, theme
  ui/screen/       pages, camera view, label painter
assets/ml/         model
```

## Run

```bash
git clone https://github.com/BaselAlbadish/Object-detection-application
cd Object-detection-application
flutter pub get
flutter run
```

Use a real phone, the simulator has no camera or fingerprint sensor. To use your own Firebase project, replace `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` and enable login with email and password.

## Known limits

- The model gives labels for the whole image. It does not tell where an object is or how far away.
- Messages after sign up are shown as text and not spoken yet.
- A password that is spoken can be heard by other people.
- After the update to the current packages, the Dart code was compiled and analyzed. It was not tested again on a phone.
