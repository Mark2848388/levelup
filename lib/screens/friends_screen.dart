import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'challenges_screen.dart';

class FriendsScreen extends StatefulWidget {
  final UserModel user;
  const FriendsScreen({super.key,required this.user});
  @override
  State<FriendsScreen> createState()=>_FriendsScreenState();
}
class _FriendsScreenState extends State<FriendsScreen> {
  final _service=UserService();
  final _code=TextEditingController();
  List<Map<String,dynamic>> _rows=[];
  List<Map<String,dynamic>> _requests=[];
  bool _loading=true;
  String? _message;
  @override void initState(){super.initState();_load();}
  @override void dispose(){_code.dispose();super.dispose();}
  Future<void> _load() async {
    setState(()=>_loading=true);
    try {
      final friendships=await _service.friendships();
      final ids=<String>{widget.user.uid};
      for(final f in friendships){if(f['status']=='accepted'){ids.add((f['user_id']==widget.user.uid?f['friend_id']:f['user_id']).toString());}}
      final board=await _service.weeklyLeaderboard(limit:100,userIds:ids.toList());
      final visible=board.where((r)=>ids.contains(r['user_id'].toString())).toList();
      visible.sort((a,b)=>(b['weekly_xp'] as num).compareTo(a['weekly_xp'] as num));
      final req=await _service.pendingRequests();
      if(mounted)setState((){_rows=visible;_requests=req;_loading=false;});
    } catch(e){if(mounted)setState((){_loading=false;_message='Не удалось загрузить друзей: $e';});}
  }
  Future<void> _search() async {
    final code=_code.text.trim().toUpperCase();
    if(code.isEmpty)return;
    try{
      final found=await _service.findByFriendCode(code);
      if(found==null){setState(()=>_message='Пользователь с таким кодом не найден');return;}
      if(found['id']==widget.user.uid){setState(()=>_message='Это твой собственный код 🙂');return;}
      await _service.sendFriendRequest(found['id'].toString());
      setState(()=>_message='Запрос отправлен: ${found['display_name']}');
      await _load();
    }catch(e){setState(()=>_message='Ошибка: $e');}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF0F0F13),
    appBar:AppBar(backgroundColor:Colors.transparent,title:const Text('Друзья')),
    body:_loading?const Center(child:CircularProgressIndicator()):RefreshIndicator(
      onRefresh:_load,child:ListView(padding:const EdgeInsets.all(16),children:[
        Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF6C5CE7),Color(0xFF00CEC9)]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('ТВОЙ КОД ДРУГА',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.bold,letterSpacing:1)),
          const SizedBox(height:8),
          Row(children:[Expanded(child:Text(widget.user.friendCode.isEmpty?'Код появится после настройки профиля':widget.user.friendCode,style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900,letterSpacing:3))),IconButton(onPressed:()=>_copy(widget.user.friendCode),icon:const Icon(Icons.copy,color:Colors.white))]),
          const Text('Поделись кодом, чтобы друзья нашли тебя',style:TextStyle(color:Colors.white70,fontSize:12)),
        ])),
        const SizedBox(height:16),
        const Text('Добавить друга',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),
        Row(children:[Expanded(child:TextField(controller:_code,textCapitalization:TextCapitalization.characters,style:const TextStyle(color:Colors.white),decoration:_dec('Введи код друга'))),const SizedBox(width:8),IconButton.filled(onPressed:_search,icon:const Icon(Icons.search))]),
        if(_message!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text(_message!,style:const TextStyle(color:Color(0xFF00CEC9)))),
        if(_requests.isNotEmpty)...[
          const SizedBox(height:22),const Text('Входящие запросы',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17)),
          ..._requests.map((r)=>Card(color:const Color(0xFF1A1A22),child:ListTile(title:Text('Запрос в друзья',style:const TextStyle(color:Colors.white)),subtitle:Text(r['user_id'].toString(),style:const TextStyle(color:Colors.white54)),trailing:TextButton(onPressed:()async{await _service.acceptFriendRequest(r['user_id'].toString());await _load();},child:const Text('Принять'))))),
        ],
        const SizedBox(height:24),
        Row(children:[const Expanded(child:Text('Недельный лидерборд',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.bold))),Text('Эта неделя',style:TextStyle(color:Colors.white.withOpacity(.45),fontSize:12))]),
        const SizedBox(height:10),
        if(_rows.isEmpty)const Padding(padding:EdgeInsets.all(26),child:Text('Пока нет друзей в рейтинге. Найди друга по коду!',textAlign:TextAlign.center,style:TextStyle(color:Colors.white54)))
        else ..._rows.asMap().entries.map((entry){final i=entry.key;final r=entry.value;final mine=r['user_id']==widget.user.uid;return Container(margin:const EdgeInsets.only(bottom:9),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:mine?const Color(0xFF6C5CE7).withOpacity(.18):const Color(0xFF1A1A22),borderRadius:BorderRadius.circular(15),border:mine?Border.all(color:const Color(0xFF6C5CE7)):null),child:Row(children:[SizedBox(width:34,child:Text(i==0?'🥇':i==1?'🥈':i==2?'🥉':'#${i+1}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${r['display_name']}${mine?' (ты)':''}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600)),Text('Lv ${r['level']} · ${r['rank']}',style:const TextStyle(color:Colors.white54,fontSize:11))])),Text('${r['weekly_xp']} XP',style:const TextStyle(color:Color(0xFF00CEC9),fontWeight:FontWeight.bold))]));}),
      ]),
    ),
  );
  void _copy(String code) async {if(code.isEmpty)return;await Clipboard.setData(ClipboardData(text:code));if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Код друга скопирован')));}
  InputDecoration _dec(String hint)=>InputDecoration(hintText:hint,filled:true,fillColor:const Color(0xFF1A1A22),border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none));
}
