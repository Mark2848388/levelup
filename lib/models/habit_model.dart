import 'package:uuid/uuid.dart';

enum HabitFrequency { daily, weekly, custom }
class HabitModel {
  final String id,userId,title,icon;
  final String? description;
  final int xpReward,currentStreak,bestStreak,targetCount;
  final HabitFrequency frequency;
  final List<int> weekDays;
  final List<DateTime> completedDates;
  final DateTime createdAt;
  final bool isActive;
  const HabitModel({required this.id,required this.userId,required this.title,this.description,this.icon='✅',this.xpReward=15,this.frequency=HabitFrequency.daily,this.weekDays=const [1,2,3,4,5,6,7],this.targetCount=1,this.currentStreak=0,this.bestStreak=0,this.completedDates=const [],required this.createdAt,this.isActive=true});
  bool isCompletedToday()=>completedDates.any((d)=>d.year==DateTime.now().year&&d.month==DateTime.now().month&&d.day==DateTime.now().day);
  HabitModel copyWith({int? currentStreak,int? bestStreak,List<DateTime>? completedDates,bool? isActive})=>HabitModel(id:id,userId:userId,title:title,description:description,icon:icon,xpReward:xpReward,frequency:frequency,weekDays:weekDays,targetCount:targetCount,currentStreak:currentStreak??this.currentStreak,bestStreak:bestStreak??this.bestStreak,completedDates:completedDates??this.completedDates,createdAt:createdAt,isActive:isActive??this.isActive);
  Map<String,dynamic> toMap()=>{'id':id,'user_id':userId,'title':title,'description':description,'icon':icon,'xp_reward':xpReward,'frequency':frequency.name,'week_days':weekDays,'target_count':targetCount,'current_streak':currentStreak,'best_streak':bestStreak,'completed_dates':completedDates.map((d)=>d.toIso8601String()).toList(),'created_at':createdAt.toIso8601String(),'is_active':isActive};
  factory HabitModel.fromMap(Map<String,dynamic> m)=>HabitModel(id:m['id'].toString(),userId:m['user_id'].toString(),title:m['title'].toString(),description:m['description'] as String?,icon:(m['icon']??'✅').toString(),xpReward:(m['xp_reward'] as num?)?.toInt()??15,frequency:HabitFrequency.values.firstWhere((f)=>f.name==m['frequency'],orElse:()=>HabitFrequency.daily),weekDays:List<int>.from(m['week_days']??[1,2,3,4,5,6,7]),targetCount:(m['target_count'] as num?)?.toInt()??1,currentStreak:(m['current_streak'] as num?)?.toInt()??0,bestStreak:(m['best_streak'] as num?)?.toInt()??0,completedDates:(m['completed_dates'] as List? ?? []).map((d)=>DateTime.parse(d.toString()).toLocal()).toList(),createdAt:DateTime.parse(m['created_at'].toString()),isActive:m['is_active'] as bool? ?? true);
  static HabitModel create({required String userId,required String title,String icon='✅',int xpReward=15})=>HabitModel(id:const Uuid().v4(),userId:userId,title:title,icon:icon,xpReward:xpReward,createdAt:DateTime.now());
}
