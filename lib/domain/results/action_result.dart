/// (NFR-ARS-09).
sealed class ActionResult {
  const ActionResult();

  factory ActionResult.success() = ActionSuccess;
  factory ActionResult.rejected(String message) = ActionRejected;

  bool get isSuccess => this is ActionSuccess;
  String get message =>
      this is ActionRejected ? (this as ActionRejected).message : '';
}

class ActionSuccess extends ActionResult {
  const ActionSuccess();
}

class ActionRejected extends ActionResult {
  const ActionRejected(this.message);

  @override
  final String message;
}
