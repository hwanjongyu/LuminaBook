import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reader_provider.g.dart';

class ReaderSessionState {
  final Book? currentBook;
  final DateTime? sessionStartTime;
  final String? lastSavedCfi;

  ReaderSessionState({
    this.currentBook,
    this.sessionStartTime,
    this.lastSavedCfi,
  });

  ReaderSessionState copyWith({
    Book? currentBook,
    DateTime? sessionStartTime,
    String? lastSavedCfi,
  }) {
    return ReaderSessionState(
      currentBook: currentBook ?? this.currentBook,
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
      lastSavedCfi: lastSavedCfi ?? this.lastSavedCfi,
    );
  }
}

@riverpod
class ReaderNotifier extends _$ReaderNotifier {
  Timer? _autoSaveTimer;

  @override
  ReaderSessionState build() {
    ref.onDispose(() {
      _autoSaveTimer?.cancel();
    });
    return ReaderSessionState();
  }

  void startSession(Book book) {
    state = ReaderSessionState(
      currentBook: book,
      sessionStartTime: DateTime.now(),
      lastSavedCfi: book.lastLocation,
    );

    // Auto-save every 10 seconds
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // 위젯에서 현재 CFI를 넘겨받아야 하므로, 
      // 실제 저장은 위젯에서 이벤트를 발생시키거나 
      // 이 프로바이더에서 CFI 상태를 직접 관리해야 함.
    });
  }

  Future<void> saveProgress(String? currentCfi) async {
    final currentBook = state.currentBook;
    if (currentBook == null) return;

    final now = DateTime.now();
    int timeDelta = 0;
    
    if (state.sessionStartTime != null) {
      timeDelta = now.difference(state.sessionStartTime!).inSeconds;
    }

    await ref.read(libraryProvider.notifier).updateBookProgress(
      currentBook,
      lastLocation: currentCfi,
      timeDelta: timeDelta,
    );

    // Update session state for next delta
    state = state.copyWith(
      sessionStartTime: now,
      lastSavedCfi: currentCfi,
    );
  }

  void endSession(String? finalCfi) async {
    await saveProgress(finalCfi);
    _autoSaveTimer?.cancel();
    state = ReaderSessionState();
  }
}
