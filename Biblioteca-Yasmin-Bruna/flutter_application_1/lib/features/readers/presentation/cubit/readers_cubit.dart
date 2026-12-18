import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/reader.dart';
import '../../domain/readers_repository.dart';

enum ReadersStatus { initial, loading, success, failure }

class ReadersState extends Equatable {
  const ReadersState({
    this.status = ReadersStatus.initial,
    this.readers = const [],
    this.selected,
    this.query = '',
    this.errorMessage,
  });

  final ReadersStatus status;
  final List<Reader> readers;
  final Reader? selected;
  final String query;
  final String? errorMessage;

  ReadersState copyWith({
    ReadersStatus? status,
    List<Reader>? readers,
    Reader? selected,
    bool clearSelected = false,
    String? query,
    String? errorMessage,
  }) {
    return ReadersState(
      status: status ?? this.status,
      readers: readers ?? this.readers,
      selected: clearSelected ? null : (selected ?? this.selected),
      query: query ?? this.query,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, readers, selected, query, errorMessage];
}

class ReadersCubit extends Cubit<ReadersState> {
  ReadersCubit(this._repository) : super(const ReadersState());

  final ReadersRepository _repository;

  /// Pesquisa leitores. Respostas antigas são ignoradas se entretanto
  /// foi feita uma pesquisa mais recente.
  Future<void> search(String query) async {
    emit(state.copyWith(status: ReadersStatus.loading, query: query));
    try {
      final readers = await _repository.search(query);
      if (state.query != query) return;
      final selected = state.selected;
      emit(
        state.copyWith(
          status: ReadersStatus.success,
          readers: readers,
          clearSelected: selected != null && !readers.contains(selected),
        ),
      );
    } on ReadersFailure catch (e) {
      if (state.query != query) return;
      emit(
        state.copyWith(status: ReadersStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      if (state.query != query) return;
      emit(
        state.copyWith(
          status: ReadersStatus.failure,
          errorMessage: 'Não foi possível carregar os leitores.',
        ),
      );
    }
  }

  void select(Reader reader) => emit(state.copyWith(selected: reader));

  void clearSelection() => emit(state.copyWith(clearSelected: true));
}
