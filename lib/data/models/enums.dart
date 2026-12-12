/// Shared enumerations for the whole data layer.
///
/// RULE: enums hold *identities*, never display text. The words the user sees
/// ("Ouverte", "Open", "مفتوحة") live in the ARB translation files and are
/// looked up by the UI. This keeps the data layer free of any language or
/// Flutter dependency.
library;

/// The 8 fixed categories used for posting, filtering and skills
/// (screen plan, section 8).
enum TaskCategory {
  design,
  photoVideo,
  translation,
  writing,
  presentations,
  techCode,
  tutoring,
  other,
}

/// The four task statuses. "Waiting for confirmation" is NOT a status: it is
/// an [TaskStatus.assigned] task whose `providerMarkedDone` flag is true.
enum TaskStatus { open, assigned, completed, cancelled }

/// Remote work or a meeting in person.
enum WorkMode { remote, inPerson }

/// The two optional verification badges (feature F3).
enum BadgeType { student, id }

/// Which side of Tasky the person is looking at: the Client | Provider switch
/// in the Home top bar. This is a UI mode, not account data (one account does
/// both), so it lives in [AppSettings], never in `AppUser`.
enum AppMode { client, provider }

/// How a badge is proven (screen P4). The student badge accepts a university
/// e-mail or a photo of the student card; the ID badge needs an ID photo.
enum VerificationMethod { universityEmail, studentCard, idPhoto }

/// Why a badge request was rejected (the "Rejected" state of P4). A code, not
/// text: the UI turns each value into a translated sentence.
enum VerificationRejection {
  unreadablePhoto,
  nameMismatch,
  expiredDocument,
  other,
}

/// Where a badge request stands. A badge is only shown when `verified`.
enum VerificationStatus { notVerified, inReview, verified, rejected }

/// State of one application to one task.
enum ApplicationStatus { pending, accepted, notSelected }

/// The role of the person being reviewed ("Reviews as provider / as client").
enum ReviewRole { asProvider, asClient }

/// Events that appear in the notification list (screen H5).
enum NotificationType {
  newApplication,
  applicationAccepted,
  applicationNotSelected,
  directRequest,
  directRequestAccepted,
  taskMarkedDone,
  taskCancelled,
  reviewReminder,
  deadlineReminder,
  unansweredApplications,
}

/// Deadline choices in the browse filter sheet.
enum DeadlineFilter { any, thisWeek, thisMonth }

/// What a report is about.
enum ReportTarget { user, task }

/// The reasons offered in the report sheet (S1).
enum ReportReason {
  scamOrFraud,
  fakeProfile,
  inappropriateContent,
  harassment,
  unsafeInPerson,
  other,
}
