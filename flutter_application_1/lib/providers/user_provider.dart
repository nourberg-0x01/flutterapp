import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  UserProvider() {
    _loadInitial();
  }

  final _uuid = const Uuid();
  late final Box<User> _box;
  final List<User> _users = [];

  List<User> get users => List.unmodifiable(_users);

  Future<void> _loadInitial() async {
    _box = Hive.box<User>('usersBox');
    _users
      ..clear()
      ..addAll(_box.values);
    notifyListeners();
  }

  Future<void> addUser({
    required String name,
    required String email,
    required String role,
  }) async {
    final user = User(id: _uuid.v4(), name: name, email: email, role: role);
    await _box.put(user.id, user);
    _users.add(user);
    notifyListeners();
  }

  Future<void> updateUser(User updated) async {
    final existing = _box.get(updated.id);
    if (existing == null) return;
    existing
      ..name = updated.name
      ..email = updated.email
      ..role = updated.role;
    await existing.save();
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _users[idx] = existing;
      notifyListeners();
    }
  }

  Future<void> deleteUser(String id) async {
    await _box.delete(id);
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }
}
