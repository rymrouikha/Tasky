// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tasky';

  @override
  String get appTagline => 'Local help, one task away';

  @override
  String get commonCategoryDesign => 'Design';

  @override
  String get commonCategoryPhotoVideo => 'Photo & video';

  @override
  String get commonCategoryTranslation => 'Translation';

  @override
  String get commonCategoryWriting => 'Writing';

  @override
  String get commonCategoryPresentations => 'Presentations';

  @override
  String get commonCategoryTechCode => 'Tech & code';

  @override
  String get commonCategoryTutoring => 'Tutoring';

  @override
  String get commonCategoryOther => 'Other';

  @override
  String get commonStatusOpen => 'Open';

  @override
  String get commonStatusAssigned => 'Assigned';

  @override
  String get commonStatusCompleted => 'Completed';

  @override
  String get commonStatusCancelled => 'Cancelled';

  @override
  String get commonBadgeStudent => 'Verified student';

  @override
  String get commonBadgeId => 'Verified ID';

  @override
  String commonAmountDzd(String amount) {
    return '$amount DZD';
  }

  @override
  String get commonTimeJustNow => 'Just now';

  @override
  String commonTimeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String commonTimeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String commonTimeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'yesterday',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeToday => 'today';

  @override
  String commonTimeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get commonTimeOverdue => 'overdue';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonErrorMessage => 'Check your connection and try again.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get authWelcomeSubtitle => 'Find help near you, or offer your skills.';

  @override
  String get authWelcomeChooseLanguage => 'Choose your language';

  @override
  String get authLanguageArabic => 'العربية';

  @override
  String get authLanguageFrench => 'Français';

  @override
  String get authLanguageEnglish => 'English';

  @override
  String get authPhoneTitle => 'Welcome to Tasky';

  @override
  String get authPhoneSubtitle =>
      'Sign in or create an account with your phone number.';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPhoneHint => '5XX XXX XXX';

  @override
  String get authPhoneInvalid => 'Enter the 9 digits after +213.';

  @override
  String get authCodeTitle => 'Verify your number';

  @override
  String get authCodeSubtitle => 'Enter the 6-digit code sent to';

  @override
  String get authCodeFieldLabel => 'SMS code';

  @override
  String get authCodeWrong => 'Wrong code. Check it and try again.';

  @override
  String get authCodeResend => 'Resend code';

  @override
  String authCodeResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authCodeResent => 'A new code was sent.';

  @override
  String get authCodeChangeNumber => 'Change number';

  @override
  String get authCodeSafetyMessage =>
      'Tasky will never ask you for this code by phone.';

  @override
  String get authCodeVerify => 'Verify and continue';

  @override
  String get authDetailsTitle => 'One profile and you\'re ready';

  @override
  String get authDetailsSubtitle =>
      'Your number is verified. Introduce yourself to the Tasky community.';

  @override
  String get authDetailsNameLabel => 'Full name';

  @override
  String get authDetailsNameHint => 'e.g. Amina Belkacem';

  @override
  String get authDetailsNameTooShort =>
      'Enter your name (at least 2 characters).';

  @override
  String get authDetailsCityLabel => 'City';

  @override
  String get authDetailsCityHint => 'Choose your city';

  @override
  String get authDetailsCityRequired => 'Choose a city.';

  @override
  String get authDetailsTermsRequired => 'Accept the terms to continue.';

  @override
  String get authDetailsCreate => 'Create my account';

  @override
  String get authModeTitle => 'How will you use Tasky?';

  @override
  String get authModeSubtitle =>
      'You can switch at any time from the home screen.';

  @override
  String get authModeClientTitle => 'I need help';

  @override
  String get authModeClientMessage => 'Post a task and receive applications.';

  @override
  String get authModeProviderTitle => 'I offer my skills';

  @override
  String get authModeProviderMessage => 'Find tasks near you and earn money.';

  @override
  String get authModeLater => 'I\'ll decide later';

  @override
  String get authSkillsTitle => 'Choose your skills';

  @override
  String get authSkillsSubtitle =>
      'We\'ll show tasks from these categories first. You can change them from your profile.';

  @override
  String get authSkillsContinue => 'Continue';

  @override
  String get authSkillsSkip => 'Skip';

  @override
  String get authPhoneHelper => 'A verification code will be sent by SMS.';

  @override
  String get authPhoneSafeTitle => 'Simple and secure';

  @override
  String get authPhoneSafeMessage =>
      'No password to remember. Your number stays private.';

  @override
  String get authPhoneNewQuestion => 'New to Tasky?';

  @override
  String get authPhoneCreateAccount => 'Create an account';

  @override
  String get authPhoneContinue => 'Continue';

  @override
  String get authCodeNetworkHint =>
      'Also check that your phone has network coverage.';

  @override
  String get authCodeSafetyTitle => 'Keep your code secret';

  @override
  String get authDetailsPhotoTitle => 'Add a photo';

  @override
  String get authDetailsPhotoSubtitle => 'Optional · Complete later';

  @override
  String get authDetailsTermsBefore => 'I accept the ';

  @override
  String get authDetailsTermsLink => 'Terms of Use';

  @override
  String get authDetailsTermsBetween => ' and the ';

  @override
  String get authDetailsPrivacyLink => 'Privacy Policy';

  @override
  String get authDetailsTermsAfter => '.';

  @override
  String get authDetailsHaveAccount => 'Already have an account?';

  @override
  String get authDetailsSignIn => 'Sign in';

  @override
  String get authComingSoon => 'Coming soon.';

  @override
  String get commonComingSoon => 'Coming soon.';

  @override
  String get profileMyTitle => 'My profile';

  @override
  String get profilePublicTitle => 'Profile';

  @override
  String get profileSettingsTooltip => 'Settings';

  @override
  String get profileMoreTooltip => 'More options';

  @override
  String get profileDeletedAccount => 'Deleted account';

  @override
  String get profileEditButton => 'Edit profile';

  @override
  String get profileGetVerified => 'Get verified';

  @override
  String get profileGetVerifiedInReview => 'A request is being reviewed.';

  @override
  String get profileStatRating => 'Rating';

  @override
  String get profileStatTasks => 'Tasks completed';

  @override
  String get profileStatReviews => 'Reviews';

  @override
  String get profileNoRating => 'New';

  @override
  String get profileSkillsTitle => 'Skills';

  @override
  String get profileNoSkills => 'No skills yet.';

  @override
  String get profilePortfolioTitle => 'Portfolio';

  @override
  String get profileReviewsTitle => 'Reviews';

  @override
  String get profileRoleProvider => 'As a provider';

  @override
  String get profileRoleClient => 'As a client';

  @override
  String profileReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count reviews)',
      one: '(1 review)',
    );
    return '$_temp0';
  }

  @override
  String get profileNoReviewsAsProvider => 'No reviews as a provider yet.';

  @override
  String get profileNoReviewsAsClient => 'No reviews as a client yet.';

  @override
  String get profileHire => 'Hire';

  @override
  String get profileReport => 'Report';

  @override
  String get profileBlock => 'Block';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileEditChangePhoto => 'Change photo';

  @override
  String get profileEditNameLabel => 'Full name';

  @override
  String get profileEditNameError => 'Enter your name (at least 2 characters).';

  @override
  String get profileEditCityLabel => 'City';

  @override
  String get profileEditBioLabel => 'Bio';

  @override
  String get profileEditBioHint => 'Introduce yourself in a few words.';

  @override
  String get profileEditTelegramLabel => 'Telegram (optional)';

  @override
  String get profileEditTelegramHint => 'username';

  @override
  String get profileEditTelegramHelper =>
      'Shared only after a task is assigned.';

  @override
  String get profileEditTelegramError => '5 to 32 letters, digits or “_”.';

  @override
  String get profileEditSkillsTitle => 'Skills';

  @override
  String get profileEditSkillsSubtitle =>
      'The categories in which you offer help.';

  @override
  String get profileEditTagsTitle => 'Tags';

  @override
  String profileEditTagsSubtitle(int max) {
    return 'Up to $max tags, for example Canva or Excel.';
  }

  @override
  String get profileEditTagHint => 'Add a tag';

  @override
  String get profileEditTagAdd => 'Add';

  @override
  String get profileEditRemove => 'Remove';

  @override
  String profileEditPortfolioSubtitle(int max) {
    return 'Up to $max portfolio items.';
  }

  @override
  String get profileEditPortfolioAdd => 'Add';

  @override
  String get profileEditPortfolioAddTitle => 'New portfolio item';

  @override
  String get profileEditPortfolioItemLabel => 'Title';

  @override
  String get profileEditPortfolioItemHint => 'e.g. Poster for the photo club';

  @override
  String get profileEditSave => 'Save';

  @override
  String get profileEditSaved => 'Profile saved.';

  @override
  String get profileEditDiscardTitle => 'Leave without saving?';

  @override
  String get profileEditDiscardMessage => 'Your changes will be lost.';

  @override
  String get profileEditDiscardConfirm => 'Leave';

  @override
  String get profileEditDiscardCancel => 'Continue';

  @override
  String get profileVerifyTitle => 'Profile verification';

  @override
  String get profileVerifyIntro =>
      'Verify your student status or identity to reassure other users.';

  @override
  String get profileVerifyStudentTitle => 'Student badge';

  @override
  String get profileVerifyStudentDescription =>
      'Confirm that you are a student to show the student badge on your profile.';

  @override
  String get profileVerifyIdTitle => 'Identity badge';

  @override
  String get profileVerifyIdDescription =>
      'Confirm your identity to build trust in your profile.';

  @override
  String get profileVerificationNotVerified => 'Not verified';

  @override
  String get profileVerificationInReview => 'In review';

  @override
  String get profileVerificationVerified => 'Verified';

  @override
  String get profileVerificationRejected => 'Rejected';

  @override
  String get profileVerifyVerifiedMessage =>
      'This badge appears on your profile.';

  @override
  String get profileVerifyInReviewMessage =>
      'We are reviewing your request. You will receive a notification.';

  @override
  String profileVerifyRejectedMessage(String reason) {
    return 'Request rejected: $reason You can try again.';
  }

  @override
  String get profileRejectionUnreadablePhoto => 'the photo was unreadable.';

  @override
  String get profileRejectionNameMismatch =>
      'the name does not match your profile.';

  @override
  String get profileRejectionExpiredDocument => 'the document has expired.';

  @override
  String get profileRejectionOther => 'the document could not be verified.';

  @override
  String get profileVerifyMethodEmail => 'University email';

  @override
  String get profileVerifyMethodCard => 'Student card';

  @override
  String get profileVerifyEmailLabel => 'University email';

  @override
  String get profileVerifyEmailHint => 'first.last@univ.dz';

  @override
  String get profileVerifyEmailError => 'Enter a valid email address.';

  @override
  String get profileVerifySendEmail => 'Send verification link';

  @override
  String get profileVerifySent => 'Request sent.';

  @override
  String get profileVerifyPrivacyTitle => 'Your documents are not kept';

  @override
  String get profileVerifyPrivacyMessage =>
      'Photos are deleted after verification. Only the badge is kept.';

  @override
  String get profileAboutTitle => 'About';

  @override
  String profileCityCountry(String city) {
    return '$city, Algeria';
  }

  @override
  String profilePortfolioCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String profileRatingOutOf5(String value) {
    return '$value / 5';
  }

  @override
  String profileReviewsSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews · $rating / 5',
      one: '1 review · $rating / 5',
    );
    return '$_temp0';
  }

  @override
  String profileSeeAllReviews(int count) {
    return 'See all $count reviews';
  }

  @override
  String profileReviewQuote(String comment) {
    return '“$comment”';
  }

  @override
  String get profileVerifyCardTitle => 'Get your profile verified';

  @override
  String get profileVerifyCardMessage =>
      'Get the Student and ID badges to build trust in your profile.';

  @override
  String get profileVerifyHeading => 'Build trust on Tasky';

  @override
  String get profileVerifyOneMethod => 'One method is enough.';

  @override
  String get profileVerifyIdDocument => 'An identity document';

  @override
  String get profileVerifyChoosePhoto => 'Choose a photo';

  @override
  String get providerSearchTitle => 'Find a provider';

  @override
  String get providerSearchHint => 'Name or skill';

  @override
  String get providerSearchCategory => 'Category';

  @override
  String get providerSearchCity => 'City';

  @override
  String get providerSearchBadge => 'Badge';

  @override
  String get providerSearchRating4 => 'Rating 4+';

  @override
  String get providerSearchAllCategories => 'All categories';

  @override
  String get providerSearchAllCities => 'All cities';

  @override
  String get providerSearchAnyBadge => 'All profiles';

  @override
  String get providerSearchResults => 'Results';

  @override
  String get providerSearchNew => 'New';

  @override
  String providerSearchTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks completed',
      one: '1 task completed',
      zero: 'No tasks completed',
    );
    return '$_temp0';
  }

  @override
  String providerSearchPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get providerSearchPrevious => 'Previous page';

  @override
  String get providerSearchNext => 'Next page';

  @override
  String get providerSearchEmptyTitle => 'No providers found';

  @override
  String get providerSearchEmptyMessage =>
      'Try another keyword or remove some filters.';

  @override
  String get providerSearchReset => 'Reset filters';

  @override
  String get homeTabHome => 'Home';

  @override
  String get homeTabTasks => 'My Tasks';

  @override
  String get homeTabMessages => 'Messages';

  @override
  String get homeTabProfile => 'Profile';

  @override
  String get homeModeClient => 'Client';

  @override
  String get homeModeProvider => 'Provider';

  @override
  String get homeNotificationsTooltip => 'Notifications';

  @override
  String get homeProfileTooltip => 'My profile';

  @override
  String get homeClientBadge => 'Client view';

  @override
  String get homeClientTitle => 'What would you like to delegate today?';

  @override
  String get homeClientSubtitle =>
      'Post your task in 2 minutes and receive offers from qualified students and providers.';

  @override
  String get homePostTask => 'Post a task';

  @override
  String get homeStatActiveTasks => 'Active tasks';

  @override
  String get homeStatApplications => 'Applications';

  @override
  String get homeStatNew => 'New';

  @override
  String get homeCategoriesTitle => 'Categories';

  @override
  String get homeCategoriesAll => 'All specialties';

  @override
  String get homeProvidersTitle => 'Find a provider';

  @override
  String get homeProvidersSubtitle =>
      'Certified and verified talent in Algeria';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeViewProfile => 'View profile';

  @override
  String get homeNoProviders => 'No providers yet.';

  @override
  String get homeActiveTitle => 'Active tasks';

  @override
  String homeSeeAllCount(int count) {
    return 'See all ($count)';
  }

  @override
  String get homeNoActiveTitle => 'No active tasks';

  @override
  String get homeNoActiveMessage => 'Post a task to receive offers.';

  @override
  String homePostedAgo(String time) {
    return 'Posted $time';
  }

  @override
  String get homeRemote => 'Remote';

  @override
  String get homeInPerson => 'In person';

  @override
  String homeDeadline(String date, String left) {
    return '$date ($left)';
  }

  @override
  String homeApplicationsReceived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications received',
      one: '1 application received',
      zero: 'No applications',
    );
    return '$_temp0';
  }

  @override
  String homeTaskProvider(String name) {
    return 'Provider: $name';
  }

  @override
  String get homeOpenTask => 'View';

  @override
  String get homeFollowTask => 'Follow';

  @override
  String get homeProviderBadge => 'Provider space';

  @override
  String get homeProviderTitle => 'Find tasks that match your skills';

  @override
  String get homeProviderSubtitle =>
      'Discover verified client opportunities across Algeria and apply in a few clicks.';

  @override
  String get homeBrowseTasks => 'Browse tasks';

  @override
  String get homeSearchTasksHint => 'Search by title, skill, city…';

  @override
  String homeAllCount(String count) {
    return 'All ($count)';
  }

  @override
  String get homeDirectRequestLabel => 'Direct request received';

  @override
  String get homeDirectIgnore => 'Ignore';

  @override
  String get homeDirectView => 'View offer';

  @override
  String get homeDirectDeclineTitle => 'Ignore this request?';

  @override
  String homeDirectDeclineMessage(String name) {
    return '$name will be told that you are not taking this task.';
  }

  @override
  String get homeDirectDeclineCancel => 'Cancel';

  @override
  String get homeDirectDeclined => 'Request ignored.';

  @override
  String get homeCompleteTitle => 'Complete your profile';

  @override
  String homeCompletePercent(int percent) {
    return '$percent %';
  }

  @override
  String get homeCompleteSkills =>
      'Choose your skills to receive matching tasks.';

  @override
  String get homeCompleteBio => 'Add a bio to introduce yourself to clients.';

  @override
  String homeCompletePortfolio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Add $count portfolio examples to increase your chances of being accepted by clients.',
      one: 'Add 1 portfolio example to increase your chances of being accepted by clients.',
    );
    return '$_temp0';
  }

  @override
  String get homeCompleteBadge =>
      'Get your profile verified to reassure clients.';

  @override
  String get homeCompleteProfileButton => 'Complete my profile';

  @override
  String get homeCompletePortfolioButton => 'Complete portfolio';

  @override
  String get homeCompleteVerifyButton => 'Get verified';

  @override
  String homeTasksInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks in progress',
      one: '1 task in progress',
    );
    return '$_temp0';
  }

  @override
  String homeApplicationsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String homeNextStep(String date) {
    return 'Next step: deliver by $date';
  }

  @override
  String get homeManage => 'Manage';

  @override
  String get homeRecommendedTitle => 'Tasks matching your skills';

  @override
  String homeRecommendedSubtitle(String skills) {
    return 'Based on your skills: $skills';
  }

  @override
  String get homeRecommendedLatest => 'The latest tasks';

  @override
  String homeDue(String date) {
    return 'Due $date';
  }

  @override
  String homeOffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offers',
      one: '1 offer',
      zero: 'No offers',
    );
    return '$_temp0';
  }

  @override
  String get homeBudgetLabel => 'Offered budget';

  @override
  String get homeNoTasksTitle => 'No tasks yet';

  @override
  String get homeNoTasksMessage =>
      'Check back soon or add skills to your profile.';

  @override
  String get taskDetailsTitle => 'Task details';

  @override
  String taskDetailsReference(String reference) {
    return 'Ref. #$reference';
  }

  @override
  String get taskDetailsBudget => 'Budget';

  @override
  String get taskDetailsDeadline => 'Deadline';

  @override
  String get taskDetailsPlace => 'Location';

  @override
  String get taskDetailsDescription => 'Description';

  @override
  String get taskDetailsReadMore => 'Read more';

  @override
  String get taskDetailsReadLess => 'Show less';

  @override
  String get taskDetailsClient => 'Client';

  @override
  String get taskDetailsAssignedProvider => 'Assigned provider';

  @override
  String taskDetailsTasksPosted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks posted',
      one: '1 task posted',
      zero: 'No tasks posted',
    );
    return '$_temp0';
  }

  @override
  String taskDetailsTasksDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks completed',
      one: '1 task completed',
      zero: 'No tasks completed',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsStatusWaiting => 'To confirm';

  @override
  String get taskDetailsSafetyTitle => 'Safety tip';

  @override
  String get taskDetailsSafetyMessage =>
      'Meet in a public place and tell someone you trust before you travel.';

  @override
  String get taskDetailsCancelReasonTitle => 'Task cancelled';

  @override
  String taskDetailsViewApplications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View applications ($count)',
      zero: 'View applications',
    );
    return '$_temp0';
  }

  @override
  String get taskDetailsOpenChat => 'Open chat';

  @override
  String get taskDetailsContact => 'Contact details';

  @override
  String get taskDetailsConfirmDone => 'Confirm completion';

  @override
  String taskDetailsRate(String name) {
    return 'Rate $name';
  }

  @override
  String get taskDetailsReviewed => 'Review sent';

  @override
  String get taskDetailsHireAgain => 'Hire again';

  @override
  String get taskDetailsApply => 'Apply';

  @override
  String get taskDetailsApplied => 'Application sent';

  @override
  String get taskDetailsAccept => 'Accept';

  @override
  String get taskDetailsDecline => 'Decline';

  @override
  String get taskDetailsWithdraw => 'Withdraw my application';

  @override
  String get taskDetailsWithdrawTitle => 'Withdraw your application?';

  @override
  String get taskDetailsWithdrawMessage =>
      'The client will no longer see it. You can apply again while the task is open.';

  @override
  String get taskDetailsWithdrawn => 'Application withdrawn.';

  @override
  String get taskDetailsMarkDone => 'Mark as completed';

  @override
  String get taskDetailsAwaitingConfirmation => 'Waiting for confirmation';

  @override
  String get taskDetailsUnavailable => 'Task no longer available';

  @override
  String get taskDetailsEdit => 'Edit';

  @override
  String get taskDetailsClose => 'Close task';

  @override
  String get taskDetailsCancel => 'Cancel task';

  @override
  String get taskDetailsReport => 'Report';

  @override
  String get taskDetailsBack => 'Back';

  @override
  String get taskDetailsMarkDoneTitle => 'Mark as completed?';

  @override
  String get taskDetailsMarkDoneMessage =>
      'The client will need to confirm that the task is complete.';

  @override
  String get taskDetailsConfirmDoneTitle => 'Confirm completion?';

  @override
  String taskDetailsConfirmDoneMessage(String name) {
    return 'You confirm that $name has completed the task. You can then rate your experience.';
  }

  @override
  String get taskDetailsCloseTitle => 'Close the task?';

  @override
  String get taskDetailsCloseMessage =>
      'It will no longer be visible and applicants will be informed.';

  @override
  String get taskDetailsCancelTitle => 'Cancel the task';

  @override
  String get taskDetailsCancelMessage =>
      'The other person will be informed. Briefly explain why.';

  @override
  String get taskDetailsCancelReasonLabel => 'Reason';

  @override
  String get taskDetailsCancelReasonHint =>
      'e.g. I am no longer available on that date.';

  @override
  String get taskDetailsDeclineTitle => 'Decline this request?';

  @override
  String get taskDetailsDeclineMessage =>
      'The client will be told that you are not taking this task.';

  @override
  String get taskDetailsMarkedDone => 'Task marked as completed.';

  @override
  String get taskDetailsConfirmed => 'Task completed. Thank you!';

  @override
  String get taskDetailsCancelled => 'Task cancelled.';

  @override
  String get taskDetailsClosed => 'Task closed.';

  @override
  String get taskDetailsAccepted =>
      'Request accepted. The task is assigned to you.';

  @override
  String get taskDetailsDeclined => 'Request declined.';

  @override
  String get postTaskTitle => 'Post a task';

  @override
  String get postTaskEditTitle => 'Edit task';

  @override
  String postTaskStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String postTaskDirectSubtitle(String step) {
    return 'Direct request · $step';
  }

  @override
  String get postTaskStepDescription => 'Description';

  @override
  String get postTaskStepDetails => 'Details';

  @override
  String get postTaskStepBudget => 'Budget and deadline';

  @override
  String get postTaskSelectedProvider => 'Selected provider';

  @override
  String get postTaskDirectHint =>
      'Your request will be sent only to this provider.';

  @override
  String get postTaskStep1Title => 'What do you need?';

  @override
  String get postTaskStep1Subtitle =>
      'Choose a category and give your task a title.';

  @override
  String get postTaskCategory => 'Category';

  @override
  String get postTaskCategoryRequired => 'Choose a category.';

  @override
  String get postTaskTaskTitle => 'Task title';

  @override
  String get postTaskTaskTitleHint => 'e.g. Maths tutoring in Algiers';

  @override
  String get postTaskTaskTitleHelper => 'A short, specific title.';

  @override
  String get postTaskTaskTitleRequired => 'Give your task a title.';

  @override
  String get postTaskStep2Title => 'Add the details';

  @override
  String get postTaskDescription => 'Description';

  @override
  String get postTaskDescriptionHint =>
      'Describe what you expect and what must be delivered.';

  @override
  String get postTaskDescriptionRequired => 'Describe your task.';

  @override
  String get postTaskMode => 'Work mode';

  @override
  String get postTaskCity => 'City';

  @override
  String get postTaskCityHint => 'Choose the city';

  @override
  String get postTaskCityRequired => 'Choose a city for an in-person task.';

  @override
  String get postTaskUseLocation => 'Use my location';

  @override
  String get postTaskLocationDenied => 'Location permission denied.';

  @override
  String get postTaskLocationUnavailable =>
      'Location unavailable. Choose the city manually.';

  @override
  String get postTaskStep3Title => 'Budget and deadline';

  @override
  String get postTaskBudget => 'Your budget';

  @override
  String get postTaskBudgetHint => 'e.g. 2000';

  @override
  String get postTaskBudgetRequired => 'Enter a budget.';

  @override
  String get postTaskDeadline => 'Deadline';

  @override
  String get postTaskDeadlineHint => 'Choose a date';

  @override
  String postTaskDeadlineHelper(String left) {
    return '$left · From today';
  }

  @override
  String get postTaskDeadlineRequired => 'Choose a date from today.';

  @override
  String get postTaskSummary => 'Summary';

  @override
  String get postTaskEditStep => 'Edit';

  @override
  String get postTaskContinue => 'Continue';

  @override
  String get postTaskPublish => 'Publish task';

  @override
  String get postTaskSendRequest => 'Send request';

  @override
  String get postTaskSave => 'Save';

  @override
  String get postTaskPublished => 'Task published.';

  @override
  String get postTaskSent => 'Request sent.';

  @override
  String get postTaskSaved => 'Task updated.';

  @override
  String get postTaskDraftRestored => 'Draft restored.';

  @override
  String get postTaskDiscardTitle => 'Discard the draft?';

  @override
  String get postTaskDiscardMessage => 'What you entered will be lost.';

  @override
  String get postTaskDiscardConfirm => 'Discard';

  @override
  String get postTaskDiscardCancel => 'Continue';

  @override
  String get rateTitle => 'Rate and review';

  @override
  String get rateSubtitle => 'Task completed';

  @override
  String rateQuestion(String name) {
    return 'How was the task with $name?';
  }

  @override
  String get rateChoose => 'Choose a rating from 1 to 5';

  @override
  String rateChosen(int stars, String word) {
    return '$stars / 5 · $word';
  }

  @override
  String rateStarLabel(int stars) {
    return '$stars out of 5';
  }

  @override
  String get rateLabel1 => 'Bad';

  @override
  String get rateLabel2 => 'Fair';

  @override
  String get rateLabel3 => 'Good';

  @override
  String get rateLabel4 => 'Very good';

  @override
  String get rateLabel5 => 'Excellent';

  @override
  String get rateCommentLabel => 'Your review (optional)';

  @override
  String get rateCommentHint => 'Share your experience…';

  @override
  String get rateVisibilityRule =>
      'Your review appears once you have both rated each other.';

  @override
  String get rateSend => 'Send my review';

  @override
  String get rateLater => 'Later';

  @override
  String get rateThanks => 'Thank you for your review!';

  @override
  String rateSaved(int stars, String name) {
    return 'Your rating of $stars / 5 for $name has been saved.';
  }

  @override
  String get rateAlreadySent => 'You have already rated this task.';

  @override
  String rateVisibleLater(String name) {
    return 'Your review will appear when $name also rates you.';
  }

  @override
  String get rateNowVisible =>
      'You have both rated each other: your reviews are now visible.';

  @override
  String get rateSeeMyTasks => 'See my tasks';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsReminders => 'Deadline reminders';

  @override
  String get settingsRemindersSubtitle =>
      'A notification the day before each deadline.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsBadges => 'Verification badges';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutTitle => 'Sign out?';

  @override
  String get settingsSignOutMessage =>
      'You can sign in again with your phone number.';

  @override
  String get settingsDeleteAccount => 'Delete my account';

  @override
  String get settingsDeleteTitle => 'Delete your account?';

  @override
  String get settingsDeleteMessage =>
      'Your name, photo, skills, badges and phone number will be erased. Your open tasks and pending applications will be closed. This action is permanent.';

  @override
  String get settingsDeleteConfirm => 'Delete';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String settingsVersion(String version) {
    return 'Tasky · version $version';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied to clipboard.';

  @override
  String get commonSeeMore => 'Show more';

  @override
  String get commonOfflineBanner => 'Offline · saved data';

  @override
  String get tasksBrowseTitle => 'Browse tasks';

  @override
  String get tasksBrowseHint => 'Search for a task…';

  @override
  String get tasksBrowseFilters => 'Filters';

  @override
  String get tasksBrowseAllCategories => 'All';

  @override
  String get tasksBrowseResults => 'Results';

  @override
  String get tasksBrowseEmptyTitle => 'No tasks found';

  @override
  String get tasksBrowseEmptyMessage =>
      'Try another keyword or remove some filters.';

  @override
  String get tasksBrowseShowMore => 'Show more tasks';

  @override
  String get tasksBrowseFilterTitle => 'Filter tasks';

  @override
  String get tasksBrowseCategories => 'Categories';

  @override
  String get tasksBrowseBudget => 'Budget (DZD)';

  @override
  String get tasksBrowseBudgetMin => 'Minimum';

  @override
  String get tasksBrowseBudgetMax => 'Maximum';

  @override
  String get tasksBrowseMode => 'Work mode';

  @override
  String get tasksBrowseAllModes => 'All';

  @override
  String get tasksBrowseCity => 'City';

  @override
  String get tasksBrowseDeadline => 'Deadline';

  @override
  String get tasksBrowseDeadlineAny => 'Any';

  @override
  String get tasksBrowseDeadlineWeek => 'This week';

  @override
  String get tasksBrowseDeadlineMonth => 'This month';

  @override
  String get tasksBrowseReset => 'Reset';

  @override
  String get tasksBrowseShowResults => 'Show results';

  @override
  String tasksBrowseResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowsePostedBy(String name) {
    return 'Posted by $name';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyMessage =>
      'New applications and reminders will appear here.';

  @override
  String get notificationsSomeone => 'Someone';

  @override
  String get notificationsUnknownTask => 'a task';

  @override
  String notificationsNewApplication(String actor, String task) {
    return '$actor applied to “$task”.';
  }

  @override
  String notificationsApplicationAccepted(String task) {
    return 'Your application for “$task” was accepted.';
  }

  @override
  String notificationsApplicationNotSelected(String task) {
    return 'Your application for “$task” was not selected.';
  }

  @override
  String notificationsDirectRequest(String actor, String task) {
    return '$actor sent you a direct request for “$task”.';
  }

  @override
  String notificationsDirectRequestAccepted(String actor, String task) {
    return '$actor accepted your request for “$task”.';
  }

  @override
  String notificationsTaskMarkedDone(String actor, String task) {
    return '$actor marked “$task” as completed.';
  }

  @override
  String notificationsTaskCancelled(String task) {
    return '“$task” was cancelled.';
  }

  @override
  String notificationsReviewReminder(String actor, String task) {
    return 'Remember to rate $actor for “$task”.';
  }

  @override
  String notificationsDeadlineReminder(String task) {
    return '“$task” is due soon.';
  }

  @override
  String notificationsUnansweredApplications(String task) {
    return 'Applications are waiting for your reply on “$task”.';
  }

  @override
  String get applyTitle => 'Apply to this task';

  @override
  String get applyMessageLabel => 'Your message';

  @override
  String get applyMessageHint =>
      'Briefly explain how you will complete the task.';

  @override
  String get applyMessageHelper => 'Between 10 and 300 characters.';

  @override
  String get applySend => 'Send my application';

  @override
  String get applySent => 'Application sent.';

  @override
  String get applicationsTitle => 'Applications';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
      zero: 'No applications',
    );
    return '$_temp0';
  }

  @override
  String get applicationsSortNewest => 'Newest';

  @override
  String get applicationsSortBest => 'Best rated';

  @override
  String get applicationsEmptyTitle => 'No applications';

  @override
  String get applicationsEmptyMessage =>
      'No applications yet. We\'ll notify you.';

  @override
  String get applicationsAccept => 'Accept';

  @override
  String get applicationsAccepted =>
      'Application accepted. The task is assigned.';

  @override
  String get applicationsAssigned => 'Task assigned';

  @override
  String get applicationsAlreadyHandled =>
      'This application has already been handled.';

  @override
  String acceptTitle(String name) {
    return 'Accept $name?';
  }

  @override
  String acceptMessage(String name) {
    return 'The task will be assigned to $name, the other applicants will be informed, and you will see each other\'s contact details.';
  }

  @override
  String get acceptConfirm => 'Confirm';

  @override
  String get myTasksSubtitle => 'Track your tasks, from posting to review.';

  @override
  String get myTasksTabOpen => 'Open';

  @override
  String get myTasksTabAssigned => 'Assigned';

  @override
  String get myTasksTabCompleted => 'Completed';

  @override
  String get myTasksTabCancelled => 'Cancelled';

  @override
  String get myTasksEmptyOpenTitle => 'No open tasks';

  @override
  String get myTasksEmptyOpenClient => 'Post a task to receive applications.';

  @override
  String get myTasksEmptyOpenProvider =>
      'Browse tasks and apply to the ones you like.';

  @override
  String get myTasksEmptyAssignedTitle => 'No assigned tasks';

  @override
  String get myTasksEmptyAssignedMessage =>
      'Tasks in progress will appear here.';

  @override
  String get myTasksEmptyCompletedTitle => 'No completed tasks';

  @override
  String get myTasksEmptyCompletedMessage =>
      'Your completed tasks will appear here.';

  @override
  String get myTasksEmptyCancelledTitle => 'No cancelled tasks';

  @override
  String get myTasksEmptyCancelledMessage =>
      'Cancelled tasks will appear here.';

  @override
  String myTasksApplicationsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
      zero: 'No applications',
    );
    return '$_temp0';
  }

  @override
  String get myTasksAssigned => 'Task assigned';

  @override
  String get myTasksApplied => 'Application sent';

  @override
  String get myTasksDirectRequest => 'Direct request';

  @override
  String get myTasksNotSelected => 'Not selected';

  @override
  String myTasksDeadline(String date) {
    return 'Due $date';
  }

  @override
  String get messagesSubtitle => 'Your conversations by task.';

  @override
  String get messagesEmptyTitle => 'No conversations';

  @override
  String get messagesEmptyMessage =>
      'A conversation opens as soon as a task is assigned.';

  @override
  String get messagesNoMessage => 'No messages yet.';

  @override
  String messagesYou(String text) {
    return 'You: $text';
  }

  @override
  String get chatFallbackTitle => 'Conversation';

  @override
  String get chatViewTask => 'View task';

  @override
  String get chatInputHint => 'Write a message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatClosed =>
      'This conversation is closed: the task is completed or cancelled.';

  @override
  String get chatEmpty => 'Say hello to start the conversation.';

  @override
  String get chatBlock => 'Block';

  @override
  String get chatReport => 'Report';

  @override
  String get chatViewProfile => 'View profile';

  @override
  String get chatContact => 'Contact details';

  @override
  String get contactSheetTitle => 'Contact details';

  @override
  String get contactPrivacy =>
      'These contact details are visible only to the two people on the task.';

  @override
  String get contactCall => 'Call';

  @override
  String get contactWhatsapp => 'WhatsApp';

  @override
  String get contactTelegram => 'Telegram';

  @override
  String get contactCopyNumber => 'Copy number';

  @override
  String get contactCopyLink => 'Copy link';

  @override
  String get contactCopied => 'Copied to clipboard.';

  @override
  String get contactUnavailable => 'No contact details are available.';

  @override
  String get reportTitle => 'Report';

  @override
  String reportTitleUser(String name) {
    return 'Report $name';
  }

  @override
  String get reportReasonScam => 'Scam or fraud';

  @override
  String get reportReasonFakeProfile => 'Fake profile';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get reportReasonUnsafe => 'Unsafe in-person meeting';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteLabel => 'Details (optional)';

  @override
  String get reportNoteHint => 'Describe the problem…';

  @override
  String get reportAlsoBlock => 'Also block this person';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSent => 'Report sent. Thank you.';

  @override
  String get reportChooseReason => 'Choose a reason.';

  @override
  String get reportBlockedToo => 'The person was also blocked.';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockMessage =>
      'You will no longer see their tasks, applications or messages, and they will no longer see yours. You can unblock them in settings.';

  @override
  String get blockConfirm => 'Block';

  @override
  String blockedMessage(String name) {
    return '$name is blocked.';
  }

  @override
  String get blockedUsersEmptyTitle => 'No blocked users';

  @override
  String get blockedUsersEmptyMessage => 'People you block will appear here.';

  @override
  String get blockedUsersUnblock => 'Unblock';

  @override
  String blockedUsersUnblocked(String name) {
    return '$name is unblocked.';
  }

  @override
  String blockedUsersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users',
      one: '1 user',
      zero: 'No users',
    );
    return '$_temp0';
  }

  @override
  String tasksBrowseShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count tasks',
      one: 'Show 1 task',
      zero: 'Show results',
    );
    return '$_temp0';
  }

  @override
  String get myTasksTabApplied => 'Applications';

  @override
  String get myTasksEmptyAppliedTitle => 'No applications';

  @override
  String get myTasksEmptyAppliedMessage =>
      'Browse tasks and apply to the ones you like.';

  @override
  String contactTitleName(String name) {
    return 'Contact $name';
  }

  @override
  String get myTasksRequestChip => 'Request';

  @override
  String get settingsSafetyTips => 'Safety tips';

  @override
  String get settingsSafetyBody =>
      'Meet in a public place. Tell someone you trust before a meeting. Never pay in advance outside the app. Report any suspicious behaviour from the ⋮ menu.';

  @override
  String get settingsTerms => 'Terms and privacy';

  @override
  String get settingsTermsBody =>
      'Tasky is an academic project at ENSIA. Demo data is stored locally on this device. By using the app, you agree to respect other users and not to post illegal or dangerous content.';
}
