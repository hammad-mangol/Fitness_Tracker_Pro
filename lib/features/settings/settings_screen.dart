import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/data/app_store.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_back_button.dart';
import '../auth/auth_screen.dart';
import 'account_settings_screen.dart';

class SettingsScreen extends StatefulWidget { const SettingsScreen({super.key}); @override State<SettingsScreen> createState()=>_SettingsScreenState(); }
class _SettingsScreenState extends State<SettingsScreen>{bool reminders=true,darkMode=AppThemeController.isDark;
 @override void initState(){super.initState();SharedPreferences.getInstance().then((p){if(mounted)setState((){reminders=p.getBool('reminders')??true;darkMode=AppThemeController.isDark;});});}
 Future<void> _logout()async{if(AppConfig.supabaseEnabled){try{await Supabase.instance.client.auth.signOut();}catch(_){}await AppStore.clearLocalProfile();}if(!mounted)return;Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const AuthScreen()),(r)=>false);}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:AppColors.background,appBar:AppBar(backgroundColor:AppColors.background,title:const Text('Settings',style:TextStyle(fontWeight:FontWeight.w800)),leading:const GlassBackButton()),body:ListView(padding:const EdgeInsets.fromLTRB(20,10,20,32),children:[
  GlassCard(padding:EdgeInsets.zero,child:Column(children:[
    _row(Icons.manage_accounts_rounded,'Account Settings','Email, password, and connected wearables',onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const AccountSettingsScreen()))),
    const Divider(color:Colors.white10,height:1,indent:54),
    _switchRow(Icons.notifications_active_rounded,'Workout Reminders','Rest timer alerts & streak nudges',reminders,(v)async{setState(()=>reminders=v);final p=await SharedPreferences.getInstance();await p.setBool('reminders',v);}),
    const Divider(color:Colors.white10,height:1,indent:54),
    _switchRow(Icons.dark_mode_rounded,'Cinematic Dark Mode','Obsidian & Liquid Glass theme',darkMode,(v)async{setState(()=>darkMode=v);await AppThemeController.setDarkMode(v);}),
  ])),
  const SizedBox(height:14),GlassCard(padding:EdgeInsets.zero,child:Column(children:[_row(Icons.shield_outlined,'Privacy Controls','Manage your personal workout data',onTap:()=>_info('Privacy Controls','Your workout records are saved to your account and only you can access them.')),const Divider(color:Colors.white10,height:1,indent:54),_row(Icons.help_outline_rounded,'Help & Support','Get help with Fitness Tracker Pro',onTap:()=>_info('Help & Support','Support options will be connected by your team.')),const Divider(color:Colors.white10,height:1,indent:54),_row(Icons.info_outline_rounded,'About Fitness Tracker Pro','Version 1.0.0',onTap:()=>_info('Fitness Tracker Pro','Your personal fitness tracking companion.'))])),
  const SizedBox(height:22),SizedBox(height:54,child:OutlinedButton.icon(onPressed:_logout,icon:const Icon(Icons.logout_rounded),label:const Text('LOG OUT'),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xFFFF7868),side:const BorderSide(color:Color(0x88FF7868)),shape:const StadiumBorder(),textStyle:const TextStyle(fontWeight:FontWeight.w900,letterSpacing:1)))),
 ]));
 Widget _row(IconData icon,String title,String subtitle,{VoidCallback? onTap})=>InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:17),child:Row(children:[Icon(icon,color:AppColors.orange,size:22),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700)),const SizedBox(height:4),Text(subtitle,style:TextStyle(color:AppColors.muted,fontSize:11))])),Icon(Icons.chevron_right_rounded,color:AppColors.muted)])));
 Widget _switchRow(IconData icon,String title,String subtitle,bool value,ValueChanged<bool> onChanged)=>Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),child:Row(children:[Icon(icon,color:AppColors.orange,size:22),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700)),const SizedBox(height:4),Text(subtitle,style:TextStyle(color:AppColors.muted,fontSize:11))])),Switch(value:value,onChanged:onChanged,activeThumbColor:AppColors.orange)]));
 void _info(String title,String text)=>showDialog<void>(context:context,builder:(c)=>AlertDialog(backgroundColor:AppColors.card,title:Text(title),content:Text(text,style:TextStyle(color:AppColors.muted)),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text('CLOSE',style:TextStyle(color:AppColors.orange)))]));
}
