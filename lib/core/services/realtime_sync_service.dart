import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class RealtimeSyncService {
  RealtimeChannel? _boardChannel;
  RealtimeChannel? _globalChannel;
  Timer? _boardDebounce;
  Timer? _globalDebounce;
  String? _subscribedBoardId;
  String? _subscribedUserId;

  void subscribeGlobal({
    required String userId,
    required VoidCallback onGlobalChange,
  }) {
    final client = SupabaseService.client;
    if (client == null) return;
    if (_subscribedUserId == userId && _globalChannel != null) return;

    unsubscribeGlobal();
    _subscribedUserId = userId;

    void trigger() {
      _globalDebounce?.cancel();
      _globalDebounce = Timer(const Duration(milliseconds: 450), onGlobalChange);
    }

    try {
      _globalChannel = client
          .channel('syt-global-$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'board_join_requests',
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'boards',
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'board_members',
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'client_requests',
            callback: (_) => trigger(),
          )
          .subscribe();
    } catch (e) {
      debugPrint('[RealtimeSyncService] subscribeGlobal error: $e');
    }
  }

  void subscribeBoard({
    required String boardId,
    required VoidCallback onBoardChange,
  }) {
    final client = SupabaseService.client;
    if (client == null) return;
    if (_subscribedBoardId == boardId && _boardChannel != null) return;

    unsubscribeBoard();
    _subscribedBoardId = boardId;

    void trigger() {
      _boardDebounce?.cancel();
      _boardDebounce = Timer(const Duration(milliseconds: 350), onBoardChange);
    }

    final boardFilter = PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'board_id',
      value: boardId,
    );

    try {
      _boardChannel = client
          .channel('syt-board-$boardId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'cards',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'lists',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'board_members',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'task_activities',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'client_requests',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'card_artifacts',
            filter: boardFilter,
            callback: (_) => trigger(),
          )
          .subscribe();
    } catch (e) {
      debugPrint('[RealtimeSyncService] subscribeBoard error: $e');
    }
  }

  void unsubscribeBoard() {
    _boardDebounce?.cancel();
    _boardDebounce = null;
    _subscribedBoardId = null;
    final channel = _boardChannel;
    _boardChannel = null;
    if (channel != null) {
      SupabaseService.client?.removeChannel(channel);
    }
  }

  void unsubscribeGlobal() {
    _globalDebounce?.cancel();
    _globalDebounce = null;
    _subscribedUserId = null;
    final channel = _globalChannel;
    _globalChannel = null;
    if (channel != null) {
      SupabaseService.client?.removeChannel(channel);
    }
  }

  void unsubscribeAll() {
    unsubscribeBoard();
    unsubscribeGlobal();
  }
}

