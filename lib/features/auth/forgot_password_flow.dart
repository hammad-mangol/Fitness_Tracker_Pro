import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/theme/app_theme.dart';

class ForgotPasswordFlow extends StatefulWidget {
  const ForgotPasswordFlow({super.key});
  @override State<ForgotPasswordFlow> createState() => _ForgotPasswordFlowState();
}
class _ForgotPasswordFlowState extends State<ForgotPasswordFlow> {
  final email = TextEditingController(), otp = TextEditingController(), password = TextEditingController(), confirm = TextEditingController();
  int step = 0; bool hide1 = true, hide2 = true;
  @override void dispose(){email.dispose();otp.dispose();password.dispose();confirm.dispose();super.dispose();}
  void message(String value)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));
  void next(){
    if(step==0 && !email.text.trim().contains('@')){message('Enter a valid email address.');return;}
    if(step==1 && !RegExp(r'^\d{6}$').hasMatch(otp.text.trim())){message('Enter the 6-digit verification code.');return;}
    if(step==2 && (password.text.length<8 || password.text!=confirm.text)){message('Use at least 8 characters and make both passwords match.');return;}
    if(step<2){setState(()=>step++);}else{message('Password reset UI completed. Real email verification will be connected by the backend team.');Navigator.pop(context);}
  }
  @override Widget build(BuildContext context){
    const titles=['Forgot password?','Verify your email','Create new password'];
    const subtitles=['Enter the email linked to your account.','Enter the 6-digit code sent to your email.','Choose a new password for your account.'];
    return Scaffold(backgroundColor:AppColors.background,appBar:AppBar(backgroundColor:AppColors.background,elevation:0,title:const Text('ACCOUNT RECOVERY'),leading:GlassBackButton(onPressed:()=>step>0?setState(()=>step--):Navigator.pop(context))),
      body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:ListView(padding:const EdgeInsets.fromLTRB(24,24,24,36),children:[
        Row(children:List.generate(3,(i)=>Expanded(child:Container(height:4,margin:EdgeInsets.only(right:i==2?0:7),decoration:BoxDecoration(color:i<=step?AppColors.orange:Colors.white12,borderRadius:BorderRadius.circular(8)))))),
        const SizedBox(height:38),Container(width:64,height:64,alignment:Alignment.center,decoration:BoxDecoration(color:AppColors.orange.withValues(alpha:.13),borderRadius:BorderRadius.circular(20)),child:Icon(step==0?Icons.lock_reset_rounded:step==1?Icons.mark_email_read_outlined:Icons.password_rounded,color:AppColors.orange,size:30)),
        const SizedBox(height:25),Text(titles[step],style:const TextStyle(fontSize:30,fontWeight:FontWeight.w900,letterSpacing:-.8)),const SizedBox(height:9),Text(subtitles[step],style:TextStyle(color:AppColors.muted,height:1.5)),const SizedBox(height:30),
        if(step==0)_field('Email address',email,Icons.mail_outline_rounded,keyboard:TextInputType.emailAddress),
        if(step==1)...[
          GlassCard(padding: const EdgeInsets.fromLTRB(16, 18, 16, 16), child: Column(children:[
            Icon(Icons.mark_email_read_rounded,color:AppColors.orange,size:34),
            const SizedBox(height:10),
            const Text('VERIFY YOUR EMAIL',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,letterSpacing:1.3)),
            const SizedBox(height:7),
            Text('Enter the 6-digit code to continue.',style:TextStyle(color:AppColors.muted,fontSize:11)),
            const SizedBox(height:18),
            TextField(controller:otp,keyboardType:TextInputType.number,textAlign:TextAlign.center,maxLength:6,inputFormatters:[FilteringTextInputFormatter.digitsOnly,LengthLimitingTextInputFormatter(6)],style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900,letterSpacing:12,color:Colors.white),decoration:InputDecoration(hintText:'••••••',counterText:'',hintStyle:TextStyle(color:AppColors.muted.withValues(alpha:.55),letterSpacing:10),filled:true,fillColor:AppColors.card,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide(color:Colors.white12)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide(color:Colors.white12)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:AppColors.orange))))
          ])),
          const SizedBox(height:12),Text('Preview mode: any six digits pass. Real email OTP is handled by the backend team.',style:TextStyle(color:AppColors.muted,fontSize:11,height:1.4))],
        if(step==2)...[_field('New password',password,Icons.lock_outline_rounded,obscure:hide1,onToggle:()=>setState(()=>hide1=!hide1)),const SizedBox(height:14),_field('Confirm password',confirm,Icons.lock_outline_rounded,obscure:hide2,onToggle:()=>setState(()=>hide2=!hide2))],
        const SizedBox(height:28),SizedBox(height:54,child:FilledButton(onPressed:next,style:FilledButton.styleFrom(backgroundColor:AppColors.orange,foregroundColor:Colors.black,shape:const StadiumBorder()),child:Text(step==2?'RESET PASSWORD':'CONTINUE',style:const TextStyle(fontWeight:FontWeight.w900,letterSpacing:.8)))),
      ])))));
  }
  Widget _field(String label,TextEditingController c,IconData icon,{TextInputType? keyboard,bool obscure=false,VoidCallback? onToggle})=>TextField(controller:c,keyboardType:keyboard,obscureText:obscure,style:const TextStyle(color:Colors.white),decoration:InputDecoration(labelText:label,prefixIcon:Icon(icon,color:AppColors.muted),suffixIcon:onToggle==null?null:IconButton(onPressed:onToggle,icon:Icon(obscure?Icons.visibility_outlined:Icons.visibility_off_outlined)),filled:true,fillColor:AppColors.card,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)));
}
