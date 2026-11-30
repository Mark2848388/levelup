import 'package:uuid/uuid.dart';

class ExerciseSet {
  final double weight;
  final int reps;
  final int? rpe;
  const ExerciseSet({required this.weight, required this.reps, this.rpe});
  Map<String,dynamic> toMap() => {'weight':weight,'reps':reps,'rpe':rpe};
  factory ExerciseSet.fromMap(Map<String,dynamic> m) => ExerciseSet(
    weight:(m['weight'] as num).toDouble(), reps:(m['reps'] as num).toInt(), rpe:(m['rpe'] as num?)?.toInt());
}
class WorkoutExercise {
  final String name, muscleGroup;
  final List<ExerciseSet> sets;
  final String? notes;
  const WorkoutExercise({required this.name,required this.muscleGroup,required this.sets,this.notes});
  int get totalReps => sets.fold(0,(s,e)=>s+e.reps);
  double get totalVolume => sets.fold(0.0,(s,e)=>s+e.weight*e.reps);
}
class WorkoutModel {
  final String id,userId,title;
  final DateTime date,createdAt;
  final int durationMinutes,xpEarned;
  final List<WorkoutExercise> exercises;
  final String? notes;
  const WorkoutModel({required this.id,required this.userId,required this.title,required this.date,required this.durationMinutes,required this.exercises,required this.xpEarned,this.notes,required this.createdAt});
  double get totalVolume => exercises.fold(0.0,(s,e)=>s+e.totalVolume);
  int get totalSets => exercises.fold(0,(s,e)=>s+e.sets.length);
  static int calculateXp({required int durationMinutes,required int totalSets,required double totalVolume}) => durationMinutes*2 + totalSets*5 + (totalVolume/100).round();
  static WorkoutModel create({required String userId,required String title,required int durationMinutes,required List<WorkoutExercise> exercises,String? notes}) {
    final now=DateTime.now();
    return WorkoutModel(id:const Uuid().v4(),userId:userId,title:title,date:now,durationMinutes:durationMinutes,exercises:exercises,xpEarned:calculateXp(durationMinutes:durationMinutes,totalSets:exercises.fold(0,(s,e)=>s+e.sets.length),totalVolume:exercises.fold(0.0,(s,e)=>s+e.totalVolume)),notes:notes,createdAt:now);
  }
  factory WorkoutModel.fromMap(Map<String,dynamic> m) {
    final nested=(m['workout_exercises'] as List? ?? []);
    return WorkoutModel(id:m['id'].toString(),userId:m['user_id'].toString(),title:m['title'].toString(),date:DateTime.parse(m['performed_at'].toString()),durationMinutes:(m['duration_minutes'] as num).toInt(),exercises:nested.map((e){
      final em=Map<String,dynamic>.from(e as Map);
      final rawSets=List<Map<String,dynamic>>.from((em['workout_sets'] as List? ?? []).map((s)=>Map<String,dynamic>.from(s as Map)));
      rawSets.sort((a,b)=>(a['set_number'] as num).compareTo(b['set_number'] as num));
      final sets=rawSets.map(ExerciseSet.fromMap).toList();
      return WorkoutExercise(name:em['name'].toString(),muscleGroup:(em['muscle_group'] ?? 'full').toString(),sets:sets,notes:em['notes'] as String?);
    }).toList(),xpEarned:(m['xp_earned'] as num?)?.toInt() ?? 0,notes:m['notes'] as String?,createdAt:DateTime.tryParse((m['created_at'] ?? '').toString()) ?? DateTime.now());
  }
}
