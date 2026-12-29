
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';

class RecordProvider extends ChangeNotifier{
  RecordProvider() {
    initialiseControllers();
  }

  void initialiseControllers() {
    recorderController = RecorderController();

    playerController5 = PlayerController();
  }
  late final RecorderController recorderController;
  late final PlayerController playerController5;

  bool isRecording = false;
  String? path1;
  void playOrPausePlayer(PlayerController controller) async {
    controller.playerState == PlayerState.playing
        ? await controller.pausePlayer()
        : await controller.startPlayer();
  }

  void startOrStopRecording() async {
    if (isRecording) {
      recorderController.reset();
      final path = await recorderController.stop(false);
      if (path != null) {
        debugPrint("Recorded file size: ${File(path).lengthSync()}");
        await playerController5.preparePlayer(path: path);
        await playerController5.setFinishMode(finishMode: FinishMode.loop);
      }
    } else {
      await recorderController.record(
          recorderSettings: const RecorderSettings(sampleRate: 16000, bitRate: 64000));
    }
    refreshWave();
      isRecording = !isRecording;
    notifyListeners();
  }

  void refreshWave() {
    if (isRecording) {
      recorderController.refresh();
    }
    notifyListeners();
  }
}