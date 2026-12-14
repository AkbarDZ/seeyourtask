import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';

class ClientStorageState {
  final List<ClientSessionRecord> savedSessions;
  final String? activeToken;
  final bool isClientModeActive;

  const ClientStorageState({
    required this.savedSessions,
    required this.activeToken,
    required this.isClientModeActive,
  });
}

class ClientSessionStorage {
  static const _sessionsKey = 'syt_client_portal_sessions_v1';
  static const _activeTokenKey = 'syt_client_active_token_v1';
  static const _clientModeKey = 'syt_client_mode_active_v1';

  Future<ClientStorageState> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getString(_sessionsKey);
      final sessions = <ClientSessionRecord>[];

      if (rawList != null && rawList.isNotEmpty) {
        final decoded = jsonDecode(rawList) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final record = ClientSessionRecord.fromJson(item);
            if (record.sessionToken.isNotEmpty && record.boardId.isNotEmpty) {
              sessions.add(record);
            }
          }
        }
      }

      sessions.sort((a, b) => b.lastAccessedAt.compareTo(a.lastAccessedAt));
      return ClientStorageState(
        savedSessions: sessions,
        activeToken: prefs.getString(_activeTokenKey),
        isClientModeActive: prefs.getBool(_clientModeKey) ?? false,
      );
    } catch (e) {
      debugPrint('[ClientSessionStorage] loadState error: $e');
      return const ClientStorageState(
        savedSessions: [],
        activeToken: null,
        isClientModeActive: false,
      );
    }
  }

  Future<List<ClientSessionRecord>> saveSession(
    ClientSessionRecord record, {
    bool setActive = true,
  }) async {
    final current = await loadState();
    final updated = List<ClientSessionRecord>.from(current.savedSessions)
      ..removeWhere(
        (s) => s.sessionToken == record.sessionToken || s.boardId == record.boardId,
      )
      ..insert(0, record);

    await _persistList(updated);
    if (setActive) {
      await setActiveToken(record.sessionToken, activeMode: true);
    }
    return updated;
  }

  Future<void> setActiveToken(String? token, {required bool activeMode}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null && token.isNotEmpty) {
        await prefs.setString(_activeTokenKey, token);
      } else {
        await prefs.remove(_activeTokenKey);
      }
      await prefs.setBool(_clientModeKey, activeMode);
    } catch (e) {
      debugPrint('[ClientSessionStorage] setActiveToken error: $e');
    }
  }

  Future<List<ClientSessionRecord>> removeSession(String token) async {
    final current = await loadState();
    final updated = current.savedSessions
        .where((s) => s.sessionToken != token)
        .toList();
    await _persistList(updated);

    if (current.activeToken == token) {
      await setActiveToken(
        updated.isNotEmpty ? updated.first.sessionToken : null,
        activeMode: current.isClientModeActive && updated.isNotEmpty,
      );
    }
    return updated;
  }

  Future<void> _persistList(List<ClientSessionRecord> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
      await prefs.setString(_sessionsKey, encoded);
    } catch (e) {
      debugPrint('[ClientSessionStorage] _persistList error: $e');
    }
  }
}

