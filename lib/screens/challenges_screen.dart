import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../models/challenge_model.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class ChallengesScreen extends StatefulWidget {
  final UserModel user;
  const ChallengesScreen({super.key, required this.user});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  final _service = UserService();
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _friends = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final challenges = await _service.myChallenges();
      final friendships = await _service.friendships();
      final friendIds = <String>{};
      for (final f in friendships) {
        if (f['status'] == 'accepted') {
          friendIds.add(
            (f['user_id'] == widget.user.uid ? f['friend_id'] : f['user_id'])
                .toString(),
          );
        }
      }
      final profiles = friendIds.isEmpty
          ? <Map<String, dynamic>>[]
          : await SupabaseProfiles.fetch(friendIds.toList());
      if (mounted) {
        setState(() {
          _items = challenges;
          _friends = profiles;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Челленджи'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _friends.isEmpty ? null : () => _showCreateSheet(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFF6C5CE7)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🔥 1 на 1 с другом',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Вызови друга на гонку XP, тренировки или калории',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_items.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            const Text('⚔️', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text(
                              _friends.isEmpty
                                  ? 'Сначала добавь друзей'
                                  : 'Нет активных челленджей',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.5)),
                            ),
                            if (_friends.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _showCreateSheet,
                                icon: const Icon(Icons.flash_on),
                                label: const Text('Вызвать друга'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  else
                    ..._items.map(_challengeCard),
                ],
              ),
            ),
    );
  }

  Widget _challengeCard(Map<String, dynamic> raw) {
    final c = ChallengeModel.fromMap(raw);
    final me = widget.user.uid;
    final isCreator = c.creatorId == me;
    final myProgress = c.progressFor(me);
    final theirProgress = c.opponentProgressFor(me);
    final target = c.targetValue;
    final pending = c.status == ChallengeStatus.pending && !isCreator;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A22),
        borderRadius: BorderRadius.circular(18),
        border: c.status == ChallengeStatus.active
            ? Border.all(color: const Color(0xFF6C5CE7).withOpacity(0.4))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(c.typeEmoji(), style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  c.title ?? c.typeTitle(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              _statusChip(c.status),
            ],
          ),
          const SizedBox(height: 12),
          _progressRow('Ты', myProgress, target, const Color(0xFF6C5CE7)),
          const SizedBox(height: 8),
          _progressRow('Соперник', theirProgress, target, const Color(0xFFFF6B6B)),
          if (pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await _service.respondChallenge(c.id, false);
                      await _load();
                    },
                    child: const Text('Отклонить'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await _service.respondChallenge(c.id, true);
                      await _load();
                    },
                    child: const Text('Принять'),
                  ),
                ),
              ],
            ),
          ],
          if (c.status == ChallengeStatus.completed && c.winnerId != null) ...[
            const SizedBox(height: 10),
            Text(
              c.winnerId == me ? '🏆 Ты победил!' : 'Соперник победил',
              style: TextStyle(
                color: c.winnerId == me
                    ? const Color(0xFF6BCB77)
                    : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _progressRow(String label, int value, int target, Color color) {
    final ratio = target == 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text('$value / $target',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }

  Widget _statusChip(ChallengeStatus s) {
    final map = {
      ChallengeStatus.pending: ('Ожидает', Colors.orange),
      ChallengeStatus.active: ('Активен', const Color(0xFF6BCB77)),
      ChallengeStatus.completed: ('Завершён', const Color(0xFF6C5CE7)),
      ChallengeStatus.declined: ('Отклонён', Colors.redAccent),
      ChallengeStatus.expired: ('Истёк', Colors.white38),
    };
    final e = map[s]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: e.$2.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(e.$1, style: TextStyle(color: e.$2, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  void _showCreateSheet() {
    String? selectedFriend;
    var type = ChallengeType.xpRace;
    final targetCtrl = TextEditingController(text: '500');
    var days = 7;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15151D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Вызвать на челлендж',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  const Text('Друг', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedFriend,
                    dropdownColor: const Color(0xFF1A1A22),
                    decoration: _dec(),
                    items: _friends
                        .map((f) => DropdownMenuItem(
                              value: f['id'].toString(),
                              child: Text(
                                f['display_name']?.toString() ?? 'Друг',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ))
                        .toList(),
                    onChanged: (v) => setModal(() => selectedFriend = v),
                  ),
                  const SizedBox(height: 12),
                  const Text('Тип', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: ChallengeType.values.map((t) {
                      final selected = type == t;
                      return ChoiceChip(
                        label: Text(ChallengeModel(
                          id: '',
                          creatorId: '',
                          opponentId: '',
                          type: t,
                          status: ChallengeStatus.pending,
                          targetValue: 0,
                          startsAt: DateTime.now(),
                          endsAt: DateTime.now(),
                          createdAt: DateTime.now(),
                        ).typeTitle()),
                        selected: selected,
                        onSelected: (_) => setModal(() => type = t),
                        selectedColor: const Color(0xFF6C5CE7),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: targetCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: _dec(hint: 'Цель (XP / тренировки / ккал)'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Дней: ', style: TextStyle(color: Colors.white70)),
                      ...[3, 7, 14].map((d) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('$d'),
                              selected: days == d,
                              onSelected: (_) => setModal(() => days = d),
                              selectedColor: const Color(0xFF6C5CE7),
                            ),
                          )),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: selectedFriend == null
                          ? null
                          : () async {
                              await _service.createChallenge(
                                opponentId: selectedFriend!,
                                type: type.name,
                                targetValue:
                                    int.tryParse(targetCtrl.text) ?? 500,
                                durationDays: days,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                              await _load();
                            },
                      child: const Text('Отправить вызов'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _dec({String? hint}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        filled: true,
        fillColor: const Color(0xFF0F0F13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      );
}

/// Small helper to fetch friend profiles without circular imports.
class SupabaseProfiles {
  static Future<List<Map<String, dynamic>>> fetch(List<String> ids) async {
    final db = Supabase.instance.client;
    return await db
        .from('profiles')
        .select('id,display_name,level,rank')
        .inFilter('id', ids);
  }
}
