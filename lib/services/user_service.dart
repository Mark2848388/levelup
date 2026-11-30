import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserService {
  final SupabaseClient _db=Supabase.instance.client;
  Future<void> addXp(String uid,int amount,{String reason='activity',String? referenceId}) async {
    await _db.rpc('award_xp',params:{'p_user_id':uid,'p_amount':amount,'p_reason':reason,'p_reference_id':referenceId});
  }
  Future<void> updateStats(String uid,Map<String,double> delta) async {
    final row=await _db.from('profiles').select('stats').eq('id',uid).single();
    final stats=Map<String,dynamic>.from(row['stats']??{});
    delta.forEach((k,v)=>stats[k]=((stats[k] as num?)?.toDouble()??0)+v);
    await _db.from('profiles').update({'stats':stats}).eq('id',uid);
  }
  Future<void> updateStreak(String uid,int streak) async {
    await _db.from('profiles').update({'current_streak':streak,'best_streak':streak}).eq('id',uid);
  }
  Future<List<UserModel>> friendsLeaderboard(List<String> friendIds) async {
    if(friendIds.isEmpty) return [];
    final rows=await _db.from('profiles').select().inFilter('id',friendIds);
    final list=rows.map((r)=>UserModel.fromMap(r)).toList();
    list.sort((a,b)=>b.totalXp.compareTo(a.totalXp));
    return list;
  }
  Future<Map<String,dynamic>?> findByFriendCode(String code) async {
    return await _db.from('profiles').select('id,display_name,friend_code,level,rank').eq('friend_code',code.trim().toUpperCase()).maybeSingle();
  }
  Future<void> sendFriendRequest(String friendId) async {
    final me=_db.auth.currentUser!.id;
    if(me==friendId) throw Exception('Нельзя добавить самого себя');
    await _db.from('friendships').insert({'user_id':me,'friend_id':friendId,'status':'pending'});
  }
  Future<void> acceptFriendRequest(String fromId) async {
    final me=_db.auth.currentUser!.id;
    await _db.from('friendships').update({'status':'accepted'}).eq('user_id',fromId).eq('friend_id',me);
  }
  Future<List<Map<String,dynamic>>> friendships() async {
    final me=_db.auth.currentUser!.id;
    return await _db.from('friendships').select().or('user_id.eq.$me,friend_id.eq.$me');
  }
  Future<List<Map<String,dynamic>>> pendingRequests() async {
    final me=_db.auth.currentUser!.id;
    return await _db.from('friendships').select('user_id').eq('friend_id',me).eq('status','pending');
  }
  Future<List<Map<String,dynamic>>> weeklyLeaderboard({int limit=50,List<String>? userIds}) async {
    if(userIds!=null && userIds.isEmpty) return [];
    if(userIds!=null) {
      return await _db.from('weekly_leaderboard').select().inFilter('user_id',userIds).order('weekly_xp',ascending:false).limit(limit);
    }
    return await _db.from('weekly_leaderboard').select().order('weekly_xp',ascending:false).limit(limit);
  }
  Future<List<Map<String,dynamic>>> xpHistory(String uid,{int days=30}) async {
    final since=DateTime.now().subtract(Duration(days:days)).toUtc().toIso8601String();
    return await _db.from('xp_history').select('id,amount,reason,created_at').eq('user_id',uid).gte('created_at',since).order('created_at');
  }
  Future<List<Map<String,dynamic>>> achievements(String uid) async {
    final rows=await _db.from('achievements').select().order('sort_order');
    final unlockedRows=await _db.from('user_achievements').select('achievement_code').eq('user_id',uid);
    final unlocked=unlockedRows.map((r)=>r['achievement_code'].toString()).toSet();
    return rows.map((r)=>{...Map<String,dynamic>.from(r),'unlocked':unlocked.contains(r['code'])}).toList();
  }
  Future<void> checkAchievements(String uid) async {
    await _db.rpc('check_and_unlock_achievements',params:{'p_user_id':uid});
  }
}
