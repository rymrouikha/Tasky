/// Why a repository call failed. The UI maps each type to a translated,
/// user-friendly message ("what happened and what to do", screen plan 11.6).
enum RepositoryErrorType {
  /// The requested record does not exist.
  notFound,

  /// The input is invalid (empty title, message too short, wrong code...).
  invalidInput,

  /// The action is not possible in the current state
  /// (accepting an applicant on a task that is no longer open...).
  invalidState,

  /// The caller may not do this (accepting on someone else's task...).
  notAllowed,
}

/// The single exception type thrown by every repository.
///
/// Throwing ONE type means a screen needs just one
/// `on RepositoryException catch (e)` and can decide from [type].
/// [message] is for developers and logs, never to be shown to users as is.
class RepositoryException implements Exception {
  const RepositoryException(this.type, this.message);

  RepositoryException.notFound(String what)
    : this(RepositoryErrorType.notFound, '$what not found.');

  RepositoryException.invalidInput(String message)
    : this(RepositoryErrorType.invalidInput, message);

  RepositoryException.invalidState(String message)
    : this(RepositoryErrorType.invalidState, message);

  RepositoryException.notAllowed(String message)
    : this(RepositoryErrorType.notAllowed, message);

  final RepositoryErrorType type;
  final String message;

  @override
  String toString() => 'RepositoryException(${type.name}): $message';
}
