/// Where saving or sharing a finished file got to.
sealed class ResultExportState {
  const ResultExportState();
}

class ResultExportIdle extends ResultExportState {
  const ResultExportIdle();
}

class ResultExportWorking extends ResultExportState {
  const ResultExportWorking();
}

/// Written to a place the user chose.
class ResultExportSaved extends ResultExportState {
  const ResultExportSaved();
}

/// It did not work. [saving] says which of the two actions failed, so the
/// message can name the right one.
class ResultExportFailed extends ResultExportState {
  const ResultExportFailed({required this.saving});

  final bool saving;
}
