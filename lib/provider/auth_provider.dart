import 'dart:math';

import 'package:eye_light/data/firebase/auth_helper.dart';
import 'package:eye_light/modle/user.dart';
import 'package:eye_light/navigator/router_class.dart';
import 'package:eye_light/resources/color_manager.dart';
import 'package:eye_light/ui/screen/auth_screens/create_acount_blind.dart';
import 'package:eye_light/ui/screen/camera_or_inquiry.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:text_to_speech/text_to_speech.dart';
import 'package:speech_to_text/speech_recognition_error.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initLanguages();
    });
    initSpeechState();
  }
  bool isCheckLogin=false;
  cahngeIscheckLogin(){
    isCheckLogin= !isCheckLogin;
    notifyListeners();
  }
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  UserApp? loggedUser;

  register() async {
    // the account name is made from the spoken name, no mail is ever sent to it
    final email = (firstNameController.text + lastNameController.text)
        .replaceAll(' ', '');
    emailController.text='$email@gmail.com';

    UserApp userApp = UserApp(
        name: firstNameController.text + lastNameController.text,
        email: emailController.text,
        password: passwordController.text);
    try {
      UserCredential x = await AuthHelper.authHelper
          .createNewAccount(userApp.email!.trim(), userApp.password!.trim());
      userApp.id = x.user!.uid;
      final snackBar = SnackBar(
        content: const Text('تمت التسجيل بنجاح'),
        backgroundColor: ColorManager.indecatorBorder,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      );
      RouterClass.routerClass.rootScaffoldMessengerKey.currentState
          ?.showSnackBar(snackBar);
      RouterClass.routerClass.pushWidgetRemovePrev(const CameraOrInquiry());
    } on FirebaseAuthException catch (e) {
      debugPrint('Registration failed: ${e.code}');
      const snackBar = SnackBar(
        content: Text('خطأ في التسجيل '),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,

      );
      RouterClass.routerClass.rootScaffoldMessengerKey.currentState
          ?.showSnackBar(snackBar);
    }
  }

  login() async {
    try {
      await AuthHelper.authHelper
          .signIn(emailController.text.trim(), passwordController.text.trim());
      if (AuthHelper.authHelper.success) {
        RouterClass.routerClass.pushWidgetReplacement(const CameraOrInquiry());
      }
      notifyListeners();
    } on Exception catch (e) {
      debugPrint('Login failed: $e');
    }
  }

  forgetPassword(String email) async {
    AuthHelper.authHelper.forgetPassword(email);
  }

  bool hasSpeech = false;
  bool logEvents = false;

  double level = 0.0;
  double minSoundLevel = 50000;
  double maxSoundLevel = -50000;
  String lastError = '';
  String lastStatus = '';
  String currentLocaleId = '';
  List<LocaleName> localeNames = [];
  final SpeechToText speech = SpeechToText();

  Future<void> initSpeechState() async {
    try {
      hasSpeech = await speech.initialize(
        onError: errorListener,
        onStatus: statusListener,
      );
      if (hasSpeech) {
        localeNames = await speech.locales();

        var systemLocale = await speech.systemLocale();
        currentLocaleId = systemLocale?.localeId ?? '';
      }
    } catch (e) {
      lastError = 'Speech recognition failed: ${e.toString()}';
      hasSpeech = false;
    }
  }

  void startListeningFirstName() => _listen(firstNameController);

  void startListeningLastName() => _listen(lastNameController);

  void startListeningPassword() =>
      _listen(passwordController, removeSpaces: true);

  void _listen(TextEditingController field, {bool removeSpaces = false}) {
    field.text = '';
    lastError = '';
    speech.listen(
      onResult: (result) {
        final words = result.recognizedWords;
        field.text = removeSpaces ? words.replaceAll(' ', '') : words;
        notifyListeners();
      },
      onSoundLevelChange: soundLevelListener,
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: currentLocaleId,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
  }

  void soundLevelListener(double level) {
    minSoundLevel = min(minSoundLevel, level);
    maxSoundLevel = max(maxSoundLevel, level);

    this.level = level;
    notifyListeners();
  }

  void errorListener(SpeechRecognitionError error) {
    _logEvent(
        'Received error status: $error, listening: ${speech.isListening}');
    lastError = '${error.errorMsg} - ${error.permanent}';
    notifyListeners();
  }

  void statusListener(String status) {
    _logEvent(
        'Received listener status: $status, listening: ${speech.isListening}');

    lastStatus = status;
    notifyListeners();
  }

  void _logEvent(String eventDescription) {
    if (logEvents) {
      var eventTime = DateTime.now().toIso8601String();
      debugPrint('$eventTime $eventDescription');
    }
  }

  final String defaultLanguage = 'en-US';
  TextToSpeech tts = TextToSpeech();
  String? language;
  String? languageCode;
  List<String> languages = <String>[];
  List<String> languageCodes = <String>[];

  Future<void> initLanguages() async {
    languageCodes = await tts.getLanguages();

    final List<String>? displayLanguages = await tts.getDisplayLanguages();
    if (displayLanguages == null) {
      return;
    }

    languages.clear();
    for (final dynamic lang in displayLanguages) {
      languages.add(lang as String);
    }

    final String? defaultLangCode = await tts.getDefaultLanguage();
    if (defaultLangCode != null && languageCodes.contains(defaultLangCode)) {
      languageCode = defaultLangCode;
    } else {
      languageCode = defaultLanguage;
    }
    language = await tts.getDisplayLanguageByCode(languageCode!);

    notifyListeners();
  }

  Future<String?> getVoiceByLang(String lang) async {
    final List<String>? voices = await tts.getVoiceByLang(languageCode!);
    if (voices != null && voices.isNotEmpty) {
      return voices.first;
    }
    return null;
  }

  void speak(String text2) {
    tts.setVolume(1);
    tts.setRate(0.9);
    if (languageCode != null) {
      tts.setLanguage(languageCode!);
    }
    tts.setPitch(0.9);
    tts.speak(text2);
  }

  final LocalAuthentication auth = LocalAuthentication();
  Future<void> authenticate() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Touch the fingerprint sensor',
        persistAcrossBackgrounding: true,
      );
      if(authenticated == true){
        User? user =FirebaseAuth.instance.currentUser;
        if (user == null) {
          RouterClass.routerClass.pushWidget(CreateAccountBlindScreen());
        } else {
          RouterClass.routerClass.pushWidgetRemovePrev(const CameraOrInquiry());
        }

      }
    } on LocalAuthException catch (e) {
      debugPrint('Fingerprint failed: ${e.code}');
      speak('Fingerprint is not available');
    }

  }
  Future<void> authenticateREgister() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Touch the fingerprint sensor',
        persistAcrossBackgrounding: true,
      );
      if(authenticated == true){
        final snackBar = SnackBar(
          content: const Text('تمت إضافة البصمة بنجاج'),
          backgroundColor: ColorManager.indecatorBorder,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,

        );
        RouterClass.routerClass.rootScaffoldMessengerKey.currentState
            ?.showSnackBar(snackBar);
      }
    } on LocalAuthException catch (e) {
      debugPrint('Fingerprint failed: ${e.code}');
      speak('Fingerprint is not available');
    }

  }
}
