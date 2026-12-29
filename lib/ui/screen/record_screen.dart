import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:eye_light/provider/record_provider.dart';
import 'package:eye_light/resources/assets_manager.dart';
import 'package:eye_light/resources/color_manager.dart';
import 'package:eye_light/ui/screen/record_help.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class RecordSecreen extends StatelessWidget{
  const RecordSecreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorManager.white,
        actions:   [
          IconButton(onPressed:(){},icon: Icon(
            Icons.mic,color: ColorManager.black,size: 32.w,),
          ),
          SizedBox(width: 10.w,),
          SvgPicture.asset(IconAssets.errorIcon),
          SizedBox(width: 10.w,)
        ],),

      body: Consumer<RecordProvider>(
        builder: (context,provider,x){
        return Container(
          width: double.infinity,
          decoration:const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImageAssets.backgrounImage),fit: BoxFit.fill
            )
          ),
          child: Column(
            children: [
              SizedBox(height: 100.h,),

              if (provider.playerController5.playerState != PlayerState.stopped) ...[
                WaveBubble(
                  playerController: provider.playerController5,
                  isPlaying: provider.playerController5.playerState == PlayerState.playing,
                  onTap: () => provider.playOrPausePlayer(provider.playerController5),
                  isSender: true,
                ),
              ],
              const Spacer(),
              GestureDetector(
                onTap: ()=>provider.startOrStopRecording(),
                child:provider.isRecording?SizedBox(
                  width: 250.w,
                  height: 120.h,
                   child: Center(
                     child: AudioWaveforms(
                      enableGesture: true,
                      size:
                      Size(MediaQuery.of(context).size.width / 2, 100),
                      recorderController: provider.recorderController,
                      waveStyle: const WaveStyle(
                        waveColor: Colors.white,
                        extendWaveform: true,
                        showMiddleLine: false,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                        color: const Color(0xFF1E1B26),
                      ),
                      padding: const EdgeInsets.only(left: 18),
                      margin: const EdgeInsets.symmetric(horizontal: 15,vertical: 15),
                  ),
                   ),
                ): Container(
                  width: 180.w,
                  height: 180.h,
                    margin: EdgeInsets.only(bottom: 16.h),
                    padding: EdgeInsets.all(50.w),
                  decoration: BoxDecoration(
                    color: ColorManager.white,
                    shape: BoxShape.circle
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                        color: ColorManager.indecatorBorder,
                        shape: BoxShape.circle
                       , boxShadow: [
                    BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.3),
                    spreadRadius: 2,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                  ],
                    ),

                  ),
                ),
              )

            ],
          ),
        );}
      ),
    );
    }
}
