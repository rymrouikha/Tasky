import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';

/// Fake content for development, demos and tests: Algerian names, everyday
/// student tasks, DZD budgets.
///
/// Every date is computed relative to "now" (the database clock) so the demo
/// never goes stale: a deadline written as "15/11/2026" would be overdue a
/// few days later.
///
/// The ids below are public so tests and the demo controls can refer to
/// specific records ("accept Amina's application on the poster task").
///
/// The signed-in user is [meId] (Yacine Benali, phone 555 12 34 56). The seed
/// is arranged so that EVERY screen and EVERY state of the task lifecycle has
/// something to show:
///
///   t_poster, t_translate, t_tutoring  open tasks of mine with applicants
///   t_slides                           assigned to Yacine M. (chat exists)
///   t_logo                             completed, no review yet (T7)
///   t_notice                           assigned to ME as a provider
///   t_direct                           a direct request waiting for me
///   t_photos, t_video, t_pc, t_cv      open tasks of others (browse, apply)
final class SeedData {
  SeedData._();

  // ---- Users --------------------------------------------------------------
  static const String meId = 'u_me';
  static const String aminaId = 'u_amina';
  static const String yacineMId = 'u_yacine_m';
  static const String linaId = 'u_lina';
  static const String amineId = 'u_amine';
  static const String karimId = 'u_karim';
  static const String sarahId = 'u_sarah';
  static const String nadiaId = 'u_nadia';

  // ---- Tasks and applications used by tests / demo ------------------------
  static const String taskPosterId = 't_poster';
  static const String taskTranslateId = 't_translate';
  static const String taskTutoringId = 't_tutoring';
  static const String taskSlidesId = 't_slides';
  static const String taskLogoId = 't_logo';
  static const String taskNoticeId = 't_notice';
  static const String taskDirectId = 't_direct';
  static const String taskPhotosId = 't_photos';
  static const String appPosterAminaId = 'a_poster_amina';
  static const String appPosterYacineMId = 'a_poster_yacine_m';

  static void populate(InMemoryDatabase db) {
    final now = db.clock();
    final today = DateTime(now.year, now.month, now.day);
    DateTime inDays(int days) => today.add(Duration(days: days));
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
        now.subtract(Duration(days: days, hours: hours, minutes: minutes));

    // ---- Users ------------------------------------------------------------
    db.users.addAll([
      const AppUser(
        id: meId,
        phone: '555123456',
        name: 'Yacine Benali',
        city: 'Alger',
        bio:
            'Étudiant en informatique. Je propose du design et des '
            'traductions entre deux cours.',
        skills: {TaskCategory.design, TaskCategory.translation},
        verifications: {BadgeType.student: VerificationStatus.verified},
      ),
      const AppUser(
        id: aminaId,
        phone: '661000001',
        name: 'Amina Belkacem',
        city: 'Alger',
        bio: 'Je crée des affiches et des présentations pour les clubs.',
        skills: {TaskCategory.design, TaskCategory.presentations},
        customTags: ['Affiches', 'Canva'],
        verifications: {BadgeType.student: VerificationStatus.verified},
      ),
      const AppUser(
        id: yacineMId,
        phone: '661000002',
        name: 'Yacine Merabet',
        city: 'Alger',
        bio: 'Étudiant en design, montage vidéo et retouche photo.',
        skills: {TaskCategory.design, TaskCategory.photoVideo},
        customTags: ['Premiere Pro'],
        verifications: {BadgeType.id: VerificationStatus.verified},
      ),
      const AppUser(
        id: linaId,
        phone: '661000003',
        name: 'Lina Bouzid',
        city: 'Alger',
        bio: 'Rédaction et traduction français, arabe et anglais.',
        skills: {TaskCategory.writing, TaskCategory.translation},
        verifications: {BadgeType.student: VerificationStatus.verified},
      ),
      const AppUser(
        id: amineId,
        phone: '661000004',
        name: 'Amine Khelifi',
        city: 'Alger',
        bio: 'Cours de soutien en mathématiques et en physique.',
        skills: {TaskCategory.tutoring},
        verifications: {
          BadgeType.student: VerificationStatus.verified,
          BadgeType.id: VerificationStatus.verified,
        },
      ),
      const AppUser(
        id: karimId,
        phone: '661000005',
        name: 'Karim Hadj',
        city: 'Alger',
        bio: 'Développeur web, je dépanne aussi les ordinateurs.',
        skills: {TaskCategory.techCode, TaskCategory.presentations},
        customTags: ['Flutter', 'Excel'],
        verifications: {BadgeType.student: VerificationStatus.verified},
      ),
      const AppUser(
        id: sarahId,
        phone: '661000006',
        name: 'Sarah Hadj',
        city: 'Alger',
        bio: 'Développeuse full-stack, je crée aussi des maquettes.',
        skills: {TaskCategory.techCode, TaskCategory.design},
        customTags: ['Figma', 'React'],
      ),
      const AppUser(
        id: nadiaId,
        phone: '661000007',
        name: 'Nadia Cherif',
        city: 'Oran',
        bio: 'Photographe, reportages et portraits.',
        skills: {TaskCategory.photoVideo, TaskCategory.writing},
        verifications: {BadgeType.student: VerificationStatus.verified},
      ),
    ]);

    // ---- Reputation history ------------------------------------------------
    // Old completed tasks between other people, each with both reviews, so
    // profiles show ratings from day one. Each helper call adds a task and its
    // two reviews (client -> provider, provider -> client).
    var historyCount = 0;
    void history({
      required String ownerId,
      required String providerId,
      required String title,
      required TaskCategory category,
      required int budget,
      required int daysAgo,
      required int ratingForProvider,
      required int ratingForClient,
      required String commentForProvider,
      String commentForClient = '',
    }) {
      final id = 't_history_${historyCount++}';
      db.tasks.add(
        Task(
          id: id,
          ownerId: ownerId,
          title: title,
          description: title,
          category: category,
          budget: budget,
          deadline: ago(days: daysAgo),
          mode: WorkMode.remote,
          createdAt: ago(days: daysAgo + 5),
          status: TaskStatus.completed,
          assignedProviderId: providerId,
          providerMarkedDone: true,
        ),
      );
      db.reviews.addAll([
        Review(
          id: 'r_${id}_p',
          taskId: id,
          authorId: ownerId,
          targetId: providerId,
          targetRole: ReviewRole.asProvider,
          rating: ratingForProvider,
          comment: commentForProvider,
          createdAt: ago(days: daysAgo - 1),
        ),
        Review(
          id: 'r_${id}_c',
          taskId: id,
          authorId: providerId,
          targetId: ownerId,
          targetRole: ReviewRole.asClient,
          rating: ratingForClient,
          comment: commentForClient,
          createdAt: ago(days: daysAgo - 1),
        ),
      ]);
    }

    history(
      ownerId: linaId,
      providerId: aminaId,
      title: 'Affiche pour le club de lecture',
      category: TaskCategory.design,
      budget: 3000,
      daysAgo: 30,
      ratingForProvider: 5,
      ratingForClient: 5,
      commentForProvider: 'Très belle affiche, livrée en avance. Merci !',
    );
    history(
      ownerId: amineId,
      providerId: aminaId,
      title: 'Présentation pour un exposé',
      category: TaskCategory.presentations,
      budget: 2500,
      daysAgo: 20,
      ratingForProvider: 5,
      ratingForClient: 4,
      commentForProvider: 'Travail soigné et communication claire.',
    );
    history(
      ownerId: linaId,
      providerId: karimId,
      title: 'Mise en forme d\'un tableau Excel',
      category: TaskCategory.techCode,
      budget: 2000,
      daysAgo: 25,
      ratingForProvider: 4,
      ratingForClient: 5,
      commentForProvider: 'Rapide et efficace.',
    );
    history(
      ownerId: aminaId,
      providerId: yacineMId,
      title: 'Montage d\'une vidéo de présentation',
      category: TaskCategory.photoVideo,
      budget: 4000,
      daysAgo: 15,
      ratingForProvider: 4,
      ratingForClient: 5,
      commentForProvider: 'Bon montage, quelques retouches demandées.',
    );
    history(
      ownerId: karimId,
      providerId: sarahId,
      title: 'Maquette d\'une application mobile',
      category: TaskCategory.design,
      budget: 6000,
      daysAgo: 40,
      ratingForProvider: 5,
      ratingForClient: 5,
      commentForProvider: 'Maquette claire, très professionnelle.',
    );
    history(
      ownerId: meId,
      providerId: linaId,
      title: 'Traduction d\'un résumé de mémoire',
      category: TaskCategory.translation,
      budget: 2500,
      daysAgo: 35,
      ratingForProvider: 5,
      ratingForClient: 5,
      commentForProvider: 'Traduction fidèle et soignée.',
      commentForClient: 'Client clair et ponctuel.',
    );

    // ---- Tasks I posted (client mode) --------------------------------------
    db.tasks.addAll([
      Task(
        id: taskPosterId,
        ownerId: meId,
        title: 'Créer une affiche pour un club',
        description:
            'Affiche A3 pour le festival du club de cinéma : '
            'titre, date et lieu. Format PDF prêt à imprimer.',
        category: TaskCategory.design,
        budget: 3000,
        deadline: inDays(4),
        mode: WorkMode.remote,
        city: 'Alger',
        createdAt: ago(hours: 2),
      ),
      Task(
        id: taskTranslateId,
        ownerId: meId,
        title: 'Traduire un document en français',
        description:
            'Document de 4 pages à traduire de l\'arabe vers le '
            'français, mise en page conservée.',
        category: TaskCategory.translation,
        budget: 2000,
        deadline: inDays(6),
        mode: WorkMode.remote,
        createdAt: ago(days: 1),
      ),
      Task(
        id: taskTutoringId,
        ownerId: meId,
        title: 'Soutien en mathématiques',
        description:
            'Deux heures de soutien pour préparer un examen de '
            'probabilités, dans un lieu public.',
        category: TaskCategory.tutoring,
        budget: 1500,
        deadline: inDays(8),
        mode: WorkMode.inPerson,
        city: 'Alger',
        createdAt: ago(days: 2),
      ),
      Task(
        id: taskSlidesId,
        ownerId: meId,
        title: 'Présentation pour le club',
        description:
            'Diaporama de 10 diapositives pour la réunion annuelle '
            'du club.',
        category: TaskCategory.presentations,
        budget: 4000,
        deadline: inDays(3),
        mode: WorkMode.remote,
        city: 'Alger',
        createdAt: ago(days: 4),
        status: TaskStatus.assigned,
        assignedProviderId: yacineMId,
      ),
      Task(
        id: taskLogoId,
        ownerId: meId,
        title: 'Logo pour une association',
        description:
            'Logo simple, en deux couleurs, pour une association '
            'de quartier.',
        category: TaskCategory.design,
        budget: 5000,
        deadline: ago(days: 2),
        mode: WorkMode.remote,
        createdAt: ago(days: 9),
        status: TaskStatus.completed,
        assignedProviderId: aminaId,
        providerMarkedDone: true,
      ),
    ]);

    db.applications.addAll([
      TaskApplication(
        id: appPosterAminaId,
        taskId: taskPosterId,
        applicantId: aminaId,
        message:
            'Je crée des affiches pour les clubs. Je peux réaliser '
            'votre visuel cette semaine.',
        createdAt: ago(minutes: 15),
      ),
      TaskApplication(
        id: appPosterYacineMId,
        taskId: taskPosterId,
        applicantId: yacineMId,
        message:
            'Étudiant en design, je vous propose une affiche claire '
            'et prête à imprimer.',
        createdAt: ago(hours: 1),
      ),
      TaskApplication(
        id: 'a_translate_lina',
        taskId: taskTranslateId,
        applicantId: linaId,
        message: 'Traductrice arabe-français, je peux livrer sous trois jours.',
        createdAt: ago(hours: 5),
      ),
      TaskApplication(
        id: 'a_translate_nadia',
        taskId: taskTranslateId,
        applicantId: nadiaId,
        message: 'Je traduis régulièrement des documents administratifs.',
        createdAt: ago(hours: 8),
      ),
      TaskApplication(
        id: 'a_tutoring_amine',
        taskId: taskTutoringId,
        applicantId: amineId,
        message:
            'Je donne des cours de maths depuis deux ans, disponible '
            'cette semaine.',
        createdAt: ago(hours: 2),
      ),
      TaskApplication(
        id: 'a_slides_yacine_m',
        taskId: taskSlidesId,
        applicantId: yacineMId,
        message: 'Je prépare votre présentation avec un design soigné.',
        createdAt: ago(days: 4, hours: -1),
        status: ApplicationStatus.accepted,
      ),
    ]);

    // ---- Tasks of other people (provider mode) ------------------------------
    db.tasks.addAll([
      Task(
        id: taskPhotosId,
        ownerId: linaId,
        title: 'Retoucher 20 photos de mariage',
        description:
            'Retouche légère (lumière et couleurs) de 20 photos, '
            'livraison en JPEG.',
        category: TaskCategory.photoVideo,
        budget: 6000,
        deadline: inDays(5),
        mode: WorkMode.remote,
        createdAt: ago(minutes: 20),
      ),
      Task(
        id: 't_video',
        ownerId: yacineMId,
        title: 'Montage d\'un reportage de 3 minutes',
        description:
            'Montage simple à partir de rushes fournis, avec titres '
            'et musique libre de droits.',
        category: TaskCategory.photoVideo,
        budget: 4500,
        deadline: inDays(7),
        mode: WorkMode.remote,
        createdAt: ago(hours: 1),
      ),
      Task(
        id: 't_pc',
        ownerId: amineId,
        title: 'Réparer un ordinateur portable lent',
        description: 'Nettoyage et réinstallation de Windows, sur place.',
        category: TaskCategory.techCode,
        budget: 2500,
        deadline: inDays(2),
        mode: WorkMode.inPerson,
        city: 'Alger',
        createdAt: ago(hours: 3),
      ),
      Task(
        id: 't_cv',
        ownerId: linaId,
        title: 'Rédiger un CV en français',
        description:
            'Mise en forme et rédaction d\'un CV d\'une page pour '
            'un étudiant en fin de cycle.',
        category: TaskCategory.writing,
        budget: 1000,
        deadline: inDays(9),
        mode: WorkMode.remote,
        createdAt: ago(days: 1, hours: 3),
      ),
      Task(
        id: 't_oran_photos',
        ownerId: nadiaId,
        title: 'Photographier un événement associatif',
        description:
            'Couverture photo d\'une soirée de deux heures, '
            '30 photos retouchées.',
        category: TaskCategory.photoVideo,
        budget: 7000,
        deadline: inDays(10),
        mode: WorkMode.inPerson,
        city: 'Oran',
        createdAt: ago(days: 2, hours: 2),
      ),
      // Assigned to ME as a provider: lets me test "Mark as completed".
      Task(
        id: taskNoticeId,
        ownerId: linaId,
        title: 'Traduire une notice technique',
        description:
            'Notice de 6 pages à traduire de l\'anglais vers le '
            'français.',
        category: TaskCategory.translation,
        budget: 3500,
        deadline: inDays(3),
        mode: WorkMode.remote,
        createdAt: ago(days: 3),
        status: TaskStatus.assigned,
        assignedProviderId: meId,
      ),
      // A direct request addressed to me.
      Task(
        id: taskDirectId,
        ownerId: karimId,
        title: 'Refonte visuelle d\'un diaporama PDF',
        description:
            'Reprendre un diaporama existant de 12 diapositives '
            'pour une présentation devant des investisseurs.',
        category: TaskCategory.presentations,
        budget: 5000,
        deadline: inDays(6),
        mode: WorkMode.remote,
        createdAt: ago(minutes: 25),
        directRequestToId: meId,
      ),
    ]);

    db.applications.add(
      TaskApplication(
        id: 'a_notice_me',
        taskId: taskNoticeId,
        applicantId: meId,
        message: 'Je peux traduire la notice sous trois jours.',
        createdAt: ago(days: 3, hours: -2),
        status: ApplicationStatus.accepted,
      ),
    );

    // ---- Chat of the assigned task ------------------------------------------
    db.messages.addAll([
      Message(
        id: 'm_1',
        taskId: taskSlidesId,
        senderId: meId,
        text: 'Bonjour ! Pouvez-vous commencer par le plan ?',
        sentAt: ago(hours: 3),
      ),
      Message(
        id: 'm_2',
        taskId: taskSlidesId,
        senderId: yacineMId,
        text: 'Bonjour, oui, je vous envoie le plan ce soir.',
        sentAt: ago(hours: 2, minutes: 40),
      ),
      Message(
        id: 'm_3',
        taskId: taskSlidesId,
        senderId: yacineMId,
        text: 'Je peux aussi ajouter une diapositive de conclusion.',
        sentAt: ago(minutes: 30),
      ),
    ]);

    // ---- Notifications for me -----------------------------------------------
    db.notifications.addAll([
      AppNotification(
        id: 'n_1',
        userId: meId,
        type: NotificationType.newApplication,
        createdAt: ago(minutes: 5),
        taskId: taskPosterId,
        taskTitle: 'Créer une affiche pour un club',
        actorName: 'Amina Belkacem',
      ),
      AppNotification(
        id: 'n_2',
        userId: meId,
        type: NotificationType.directRequest,
        createdAt: ago(minutes: 25),
        taskId: taskDirectId,
        taskTitle: 'Refonte visuelle d\'un diaporama PDF',
        actorName: 'Karim Hadj',
      ),
      AppNotification(
        id: 'n_3',
        userId: meId,
        type: NotificationType.reviewReminder,
        createdAt: ago(days: 1),
        taskId: taskLogoId,
        taskTitle: 'Logo pour une association',
        actorName: 'Amina Belkacem',
      ),
      AppNotification(
        id: 'n_4',
        userId: meId,
        type: NotificationType.deadlineReminder,
        createdAt: ago(days: 1, hours: 2),
        taskId: taskSlidesId,
        taskTitle: 'Présentation pour le club',
        isRead: true,
      ),
    ]);
  }
}
