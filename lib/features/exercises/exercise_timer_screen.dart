import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/exercise_image.dart';
import '../../core/widgets/glass_back_button.dart';
import '../workouts/workout_complete_screen.dart';
import 'exercise_data.dart';

class ExerciseTimerScreen extends StatefulWidget {
 const ExerciseTimerScreen({super.key,required this.exercise,required this.duration,this.sessionExercises,this.totalSets=3});
 final ExerciseItem exercise; final Duration duration; final List<ExerciseItem>? sessionExercises; final int totalSets;
 @override State<ExerciseTimerScreen> createState()=>_ExerciseTimerScreenState();
}
class _ExerciseTimerScreenState extends State<ExerciseTimerScreen>{late int remaining;Timer? ticker;final AudioPlayer player=AudioPlayer();bool running=false,completed=false,alarmFailed=false;
 List<ExerciseItem> get session=>widget.sessionExercises??[widget.exercise];
 @override void initState(){super.initState();remaining=widget.duration.inSeconds;}
 void start(){if(completed||running)return;setState(()=>running=true);ticker?.cancel();ticker=Timer.periodic(const Duration(seconds:1),(_){if(!mounted)return;if(remaining<=1){setState(()=>remaining=0);ticker?.cancel();setState(() { running = false; completed = true; });ringAlarm();}else{setState(()=>remaining--);}});}
 Future<void> ringAlarm()async{try{await player.setReleaseMode(ReleaseMode.loop);await player.play(AssetSource('audio/workout_alarm.wav'));}catch(_){if(mounted)setState(()=>alarmFailed=true);}if(!mounted)return;showDialog<void>(context:context,barrierDismissible:false,builder:(d)=>AlertDialog(backgroundColor:AppColors.card,icon:Icon(Icons.notifications_active_rounded,color:AppColors.orange,size:38),title:const Text('Time is complete!'),content:Text('${widget.exercise.name} timer has finished.',textAlign:TextAlign.center),actions:[Center(child:FilledButton(onPressed:()async{await player.stop();if(d.mounted)Navigator.pop(d);if(!mounted)return;Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(_)=>WorkoutCompleteScreen(title:session.length>1?'Training Session':'${widget.exercise.name} Session',minutes:widget.duration.inMinutes,exercises:session,totalSets:widget.totalSets)));},style:FilledButton.styleFrom(backgroundColor:AppColors.orange,foregroundColor:Colors.black),child:const Text('VIEW WORKOUT SUMMARY')))]));}
 Future<void> pause()async{ticker?.cancel();if(mounted)setState(()=>running=false);}
 Future<void> reset()async{ticker?.cancel();await player.stop();if(mounted)setState(()=>remaining=widget.duration.inSeconds);setStateIfMounted(()=>running=false,()=>completed=false,()=>alarmFailed=false);}
 void setStateIfMounted(VoidCallback a,VoidCallback b,VoidCallback c){if(mounted)setState((){a();b();c();});}
 String get timeText=>'${(remaining~/60).toString().padLeft(2,'0')}:${(remaining%60).toString().padLeft(2,'0')}';
 @override void dispose(){ticker?.cancel();player.dispose();super.dispose();}
 @override Widget build(BuildContext context){final progress=1-remaining/widget.duration.inSeconds;return Scaffold(backgroundColor:AppColors.background,appBar:AppBar(title:const Text('LIVE SESSION'),leading:const GlassBackButton(icon:Icons.close_rounded)),body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(22,12,22,30),children:[
 ClipRRect(borderRadius:BorderRadius.circular(22),child:Stack(alignment:Alignment.bottomLeft,children:[ExerciseImage(assetPath: widget.exercise.image, icon: widget.exercise.icon, height: 210, width: double.infinity),Container(height:210,decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Color(0xEE090909)]))),Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('CURRENT EXERCISE',style:TextStyle(color:AppColors.orange,fontSize:10,letterSpacing:1.6,fontWeight:FontWeight.bold)),const SizedBox(height:5),Text(widget.exercise.name,style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800))]))])),
 const SizedBox(height:18),Row(children:[Expanded(child:Text('EXERCISE 01 / ${session.length.toString().padLeft(2,'0')}',style:TextStyle(color:AppColors.orange,fontSize:10,letterSpacing:1.5,fontWeight:FontWeight.bold))),Text('${widget.totalSets} SETS PLANNED',style:TextStyle(color:AppColors.muted,fontSize:10))]),const SizedBox(height:22),Center(child:Text(completed?'SESSION COMPLETE':running?'TIMER RUNNING':'READY WHEN YOU ARE',style:TextStyle(color:AppColors.muted,letterSpacing:2,fontSize:11,fontWeight:FontWeight.bold))),const SizedBox(height:18),
 Center(child:SizedBox(width:250,height:250,child:Stack(alignment:Alignment.center,children:[SizedBox.expand(child:CircularProgressIndicator(value:progress,strokeWidth:12,strokeCap:StrokeCap.round,backgroundColor:Colors.white10,color:AppColors.orange)),Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.timer_outlined,color:AppColors.orange,size:27),const SizedBox(height:8),Text(timeText,style:const TextStyle(fontSize:48,fontWeight:FontWeight.w800,fontFeatures:[FontFeature.tabularFigures()])),Text('TIME REMAINING',style:TextStyle(color:AppColors.muted,letterSpacing:1.5,fontSize:10))])]))),const SizedBox(height:25),
 Row(children:[Expanded(child:OutlinedButton.icon(onPressed:completed?reset:running?pause:start,icon:Icon(running?Icons.pause_rounded:completed?Icons.replay_rounded:Icons.play_arrow_rounded),label:Text(running?'PAUSE':completed?'RESTART':'START'),style:OutlinedButton.styleFrom(foregroundColor:AppColors.orange,side:BorderSide(color:AppColors.orange),padding:const EdgeInsets.symmetric(vertical:16)))),const SizedBox(width:12),Expanded(child:FilledButton.icon(onPressed:reset,icon:const Icon(Icons.refresh_rounded),label:const Text('RESET'),style:FilledButton.styleFrom(backgroundColor:AppColors.orange,foregroundColor:Colors.black,padding:const EdgeInsets.symmetric(vertical:16))))]),
 if(alarmFailed)Padding(padding:EdgeInsets.only(top:12),child:Text('Alarm audio could not play. Check your device volume.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted,fontSize:11))),const SizedBox(height:18),Text('Keep this screen open while the timer runs. Background alarms require additional Android integration.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted,fontSize:11,height:1.45))
 ])));}
}
