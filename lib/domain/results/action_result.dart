/// Outcome of an action that can be rejected by a game rule, returned by a
/// use-case to its ViewModel (e.g. "Masih kenyang" when feeding a full pet).
///
/// It only covers rule rejections. Service failures (e.g. 'shop_busy') are
/// still exceptions, and the ViewModel turns them into a screen message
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

  /// The exact Indonesian text for the SnackBar, taken from [Messages].
  @override
  final String message;
}
