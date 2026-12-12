/// What a mutation (create, update, delete...) answers: did it work, and if
/// not, why. The screens decide what to show; [message] is for developers and
/// logs, never to be shown to users as is.
class ReturnResult {
  const ReturnResult({required this.state, this.message = ''});

  const ReturnResult.success([this.message = '']) : state = true;

  const ReturnResult.failure([this.message = '']) : state = false;

  /// True when the operation worked.
  final bool state;

  final String message;

  @override
  String toString() => 'ReturnResult(state: $state, message: $message)';
}
