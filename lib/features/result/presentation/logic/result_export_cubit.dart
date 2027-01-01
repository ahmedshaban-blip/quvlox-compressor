import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/services/result_exporter.dart';
import 'result_export_state.dart';

/// Saves or shares one finished file.
///
/// A cancelled save dialog is not a failure: it goes back to idle, quietly.
class ResultExportCubit extends Cubit<ResultExportState> {
  ResultExportCubit(this._exporter) : super(const ResultExportIdle());

  final ResultExporter _exporter;

  Future<void> save({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    if (isClosed || state is ResultExportWorking) return;
    emit(const ResultExportWorking());
    try {
      final SaveOutcome outcome = await _exporter.save(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );
      if (isClosed) return;
      emit(switch (outcome) {
        SaveOutcome.saved => const ResultExportSaved(),
        SaveOutcome.cancelled => const ResultExportIdle(),
        SaveOutcome.permissionDenied => const ResultExportDenied(),
        SaveOutcome.failed => const ResultExportFailed(saving: true),
      });
    } on Object {
      if (isClosed) return;
      emit(const ResultExportFailed(saving: true));
    }
  }

  /// Saves a finished video, from its path or its bytes.
  Future<void> saveVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    if (isClosed || state is ResultExportWorking) return;
    emit(const ResultExportWorking());
    try {
      final SaveOutcome outcome = await _exporter.saveVideo(
        fileName: fileName,
        path: path,
        bytes: bytes,
        mimeType: mimeType,
      );
      if (isClosed) return;
      emit(switch (outcome) {
        SaveOutcome.saved => const ResultExportSaved(),
        SaveOutcome.cancelled => const ResultExportIdle(),
        SaveOutcome.permissionDenied => const ResultExportDenied(),
        SaveOutcome.failed => const ResultExportFailed(saving: true),
      });
    } on Object {
      if (isClosed) return;
      emit(const ResultExportFailed(saving: true));
    }
  }

  /// Shares a finished video, from its path or its bytes.
  Future<void> shareVideo({
    required String fileName,
    String? path,
    Uint8List? bytes,
    String mimeType = 'video/mp4',
  }) async {
    if (isClosed || state is ResultExportWorking) return;
    emit(const ResultExportWorking());
    try {
      final bool shared = await _exporter.shareVideo(
        fileName: fileName,
        path: path,
        bytes: bytes,
        mimeType: mimeType,
      );
      if (isClosed) return;
      emit(shared ? const ResultExportSaved() : const ResultExportIdle());
    } on Object {
      if (isClosed) return;
      emit(const ResultExportFailed(saving: false));
    }
  }

  Future<void> share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    if (isClosed || state is ResultExportWorking) return;
    emit(const ResultExportWorking());
    try {
      final bool shared = await _exporter.share(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      );
      if (isClosed) return;
      emit(shared ? const ResultExportSaved() : const ResultExportIdle());
    } on Object {
      if (isClosed) return;
      emit(const ResultExportFailed(saving: false));
    }
  }
}
