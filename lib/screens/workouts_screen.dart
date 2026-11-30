import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout_model.dart';
import '../services/workout_service.dart';

class WorkoutsScreen extends StatefulWidget {
  final String userId;
  const WorkoutsScreen({super.key,required this.userId});
  @override State<WorkoutsScreen> createState()=>_WorkoutsScreenState();
}
class _WorkoutsScreenState extends State<WorkoutsScreen> {
  final _service=WorkoutService();
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFF0F0F13),
    appBar:AppBar(backgroundColor:Colors.transparent,title:const Text('Тренировки'),actions:[IconButton(onPressed:()=>_showLog(context),icon:const Icon(Icons.add,color:Colors.white))]),
    body:StreamBuilder<List<WorkoutModel>>(
      stream:_service.workoutsStream(widget.userId),
      builder:(context,snapshot){
        if(snapshot.hasError)return Center(child:Text('Ошибка загрузки: ${snapshot.error}',style:const TextStyle(color:Colors.white70)));
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        final items=snapshot.data??[];
        if(items.isEmpty)return Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('🏋️',style:TextStyle(fontSize:52)),const SizedBox(height:12),const Text('Тренировок пока нет',style:TextStyle(color:Colors.white,fontSize:18)),const SizedBox(height:8),const Text('Добавь упражнения и записывай каждый подход',style:TextStyle(color:Colors.white54)),const SizedBox(height:18),FilledButton.icon(onPressed:()=>_showLog(context),icon:const Icon(Icons.add),label:const Text('Записать тренировку'))]));
        return ListView.builder(padding:const EdgeInsets.all(16),itemCount:items.length,itemBuilder:(context,i){
          final w=items[i];final date=DateFormat('d MMM yyyy · HH:mm').format(w.date.toLocal());
          return Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF1A1A22),borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Expanded(child:Text(w.title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:17))),Text('+${w.xpEarned} XP',style:const TextStyle(color:Color(0xFF00CEC9),fontWeight:FontWeight.bold))]),
            const SizedBox(height:5),Text('$date · ${w.durationMinutes} мин · ${w.totalSets} подходов',style:const TextStyle(color:Colors.white54,fontSize:12)),
            const SizedBox(height:12),
            ...w.exercises.map((e)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(e.name,style:const TextStyle(color:Color(0xFFB9A6FF),fontWeight:FontWeight.w600)),
              const SizedBox(height:4),
              ...e.sets.asMap().entries.map((entry){final n=entry.key+1;final s=entry.value;return Padding(padding:const EdgeInsets.only(left:4,bottom:2),child:Text('Подход $n  ·  ${s.weight.toStringAsFixed(s.weight.truncateToDouble()==s.weight?0:1)} кг × ${s.reps} повторений${s.rpe==null?'':' · RPE ${s.rpe}'}',style:const TextStyle(color:Colors.white70,fontSize:12)));}),
            ]))),
            if(w.notes!=null&&w.notes!.isNotEmpty)Text('Заметка: ${w.notes}',style:const TextStyle(color:Colors.white38,fontSize:12)),
            const Divider(color:Colors.white10),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Объём: ${w.totalVolume.toStringAsFixed(0)} кг',style:const TextStyle(color:Colors.white54,fontSize:12)),Text('${w.exercises.length} упражн.',style:const TextStyle(color:Colors.white54,fontSize:12))])
          ]));
        });
      },
    ),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>_showLog(context),backgroundColor:const Color(0xFF6C5CE7),icon:const Icon(Icons.add),label:const Text('Тренировка')),
  );

  void _showLog(BuildContext context){
    final title=TextEditingController(text:'Силовая тренировка');
    final duration=TextEditingController(text:'45');
    final note=TextEditingController();
    final drafts=<_ExerciseDraft>[_ExerciseDraft()];
    showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:const Color(0xFF15151D),shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(24))),builder:(ctx){
      return StatefulBuilder(builder:(ctx,setModal)=>Padding(padding:EdgeInsets.only(left:18,right:18,top:20,bottom:MediaQuery.of(ctx).viewInsets.bottom+20),child:SizedBox(height:MediaQuery.of(ctx).size.height*.82,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Expanded(child:Text('Новая тренировка',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.bold))),IconButton(onPressed:()=>Navigator.pop(ctx),icon:const Icon(Icons.close,color:Colors.white54))]),
        const SizedBox(height:12),
        TextField(controller:title,style:const TextStyle(color:Colors.white),decoration:_dec('Название тренировки')),
        const SizedBox(height:8),
        TextField(controller:duration,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:_dec('Длительность, минут')),
        const SizedBox(height:8),
        TextField(controller:note,style:const TextStyle(color:Colors.white),decoration:_dec('Заметки (необязательно)')),
        const SizedBox(height:14),
        Row(children:[const Expanded(child:Text('Упражнения и подходы',style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold,fontSize:16))),TextButton.icon(onPressed:()=>setModal(()=>drafts.add(_ExerciseDraft())),icon:const Icon(Icons.add),label:const Text('Упражнение'))]),
        Expanded(child:ListView.builder(itemCount:drafts.length,itemBuilder:(ctx,index){
          final d=drafts[index];
          return Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF20202B),borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Expanded(child:TextField(controller:d.name,style:const TextStyle(color:Colors.white),decoration:_dec('Название упражнения'))),IconButton(onPressed:()=>setModal(()=>drafts.removeAt(index)),icon:const Icon(Icons.delete_outline,color:Colors.redAccent))]),
            const SizedBox(height:8),
            TextField(controller:d.muscle,style:const TextStyle(color:Colors.white),decoration:_dec('Группа мышц (грудь, спина, ноги...)')),
            const SizedBox(height:8),
            ...d.sets.asMap().entries.map((entry){final si=entry.key;final s=entry.value;return Padding(padding:const EdgeInsets.only(bottom:7),child:Row(children:[
              SizedBox(width:28,child:Text('#${si+1}',style:const TextStyle(color:Colors.white54))),
              Expanded(child:TextField(controller:s.weight,keyboardType:const TextInputType.numberWithOptions(decimal:true),style:const TextStyle(color:Colors.white),decoration:_dec('Вес, кг'))),
              const SizedBox(width:7),
              Expanded(child:TextField(controller:s.reps,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:_dec('Повторы'))),
              const SizedBox(width:7),
              SizedBox(width:58,child:TextField(controller:s.rpe,keyboardType:TextInputType.number,style:const TextStyle(color:Colors.white),decoration:_dec('RPE'))),
              IconButton(onPressed:()=>setModal(()=>d.sets.removeAt(si)),icon:const Icon(Icons.remove_circle_outline,color:Colors.white38,size:20)),
            ]));}),
            TextButton.icon(onPressed:()=>setModal(()=>d.sets.add(_SetDraft())),icon:const Icon(Icons.add,size:17),label:const Text('Добавить подход')),
          ]));
        })),
        const SizedBox(height:10),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:()async{
          final exercises=<WorkoutExercise>[];
          for(final d in drafts){
            if(d.name.text.trim().isEmpty)continue;
            final sets=d.sets.map((s)=>ExerciseSet(weight:double.tryParse(s.weight.text.replaceAll(',','.'))??0,reps:int.tryParse(s.reps.text)??0,rpe:int.tryParse(s.rpe.text))).where((s)=>s.reps>0).toList();
            if(sets.isNotEmpty)exercises.add(WorkoutExercise(name:d.name.text.trim(),muscleGroup:d.muscle.text.trim().isEmpty?'full':d.muscle.text.trim(),sets:sets));
          }
          if(exercises.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Добавь хотя бы одно упражнение и подход')));return;}
          final w=WorkoutModel.create(userId:widget.userId,title:title.text.trim().isEmpty?'Тренировка':title.text.trim(),durationMinutes:int.tryParse(duration.text)??45,exercises:exercises,notes:note.text.trim().isEmpty?null:note.text.trim());
          try{await _service.saveWorkout(w);if(ctx.mounted){Navigator.pop(ctx);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Тренировка сохранена · +${w.xpEarned} XP'),backgroundColor:const Color(0xFF6C5CE7)));}}
          catch(e){if(ctx.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Не удалось сохранить: $e')));}
        },child:const Padding(padding:EdgeInsets.symmetric(vertical:14),child:Text('Сохранить тренировку')))),
      ]))));
    });
  }
  InputDecoration _dec(String hint)=>InputDecoration(hintText:hint,hintStyle:const TextStyle(color:Colors.white38,fontSize:12),isDense:true,filled:true,fillColor:const Color(0xFF111119),contentPadding:const EdgeInsets.symmetric(horizontal:10,vertical:12),border:OutlineInputBorder(borderRadius:BorderRadius.circular(10),borderSide:BorderSide.none));
}
class _ExerciseDraft{
  final name=TextEditingController();
  final muscle=TextEditingController(text:'full');
  final sets=<_SetDraft>[_SetDraft()];
}
class _SetDraft{
  final weight=TextEditingController(text:'0');
  final reps=TextEditingController(text:'10');
  final rpe=TextEditingController();
}
