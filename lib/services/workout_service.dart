import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/workout_model.dart';
import 'user_service.dart';

class WorkoutService {
  final SupabaseClient _db=Supabase.instance.client;
  final UserService _users=UserService();
  Stream<List<WorkoutModel>> workoutsStream(String uid,{int limit=30}) {
    return _db.from('workouts').stream(primaryKey:['id']).eq('user_id',uid).order('performed_at',ascending:false).asyncMap((rows) async {
      if(rows.isEmpty) return <WorkoutModel>[];
      final ids=rows.map((r)=>r['id']).toList();
      final nested=await _db.from('workouts').select('*,workout_exercises(*,workout_sets(*))').inFilter('id',ids).order('performed_at',ascending:false);
      return nested.map((r)=>WorkoutModel.fromMap(r)).toList();
    }).map((list)=>list.take(limit).toList());
  }
  Future<void> saveWorkout(WorkoutModel w) async {
    await _db.from('workouts').insert({'id':w.id,'user_id':w.userId,'title':w.title,'performed_at':w.date.toUtc().toIso8601String(),'duration_minutes':w.durationMinutes,'xp_earned':w.xpEarned,'notes':w.notes});
    for(final exercise in w.exercises){
      final ex=await _db.from('workout_exercises').insert({'workout_id':w.id,'name':exercise.name,'muscle_group':exercise.muscleGroup,'notes':exercise.notes}).select('id').single();
      for(var i=0;i<exercise.sets.length;i++){
        final s=exercise.sets[i];
        await _db.from('workout_sets').insert({'exercise_id':ex['id'],'set_number':i+1,'weight':s.weight,'reps':s.reps,'rpe':s.rpe});
      }
    }
    // Touch the parent row after nested rows are inserted so the workout stream refreshes.
    await _db.from('workouts').update({'notes':w.notes}).eq('id',w.id);
    await _users.addXp(w.userId,w.xpEarned,reason:'workout',referenceId:w.id);
    await _users.updateStats(w.userId,{'strength':0.5,'endurance':w.durationMinutes/20.0,'discipline':0.4});
    await _users.checkAchievements(w.userId);
  }
}
