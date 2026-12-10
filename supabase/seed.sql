-- Tasky demo data, generated from lib/data/seed/seed_data.dart
-- by tool/generate_supabase_seed.dart. Do not edit by hand.
-- Dates are relative to 2026-12-10T20:18:13.020342.
-- Safe to run twice: existing rows are kept.

begin;

insert into public.users (id, phone, name, city, bio, skills, custom_tags, portfolio, verifications, rejections, is_deleted) values
  ('u_me', '555123456', 'Yacine Benali', 'Alger', 'Étudiant en informatique. Je propose du design et des traductions entre deux cours.', '["design","translation"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '{"student":"verified","id":"rejected"}'::jsonb, '{"id":"unreadablePhoto"}'::jsonb, false),
  ('u_amina', '661000001', 'Amina Belkacem', 'Alger', 'Je crée des affiches et des présentations pour les clubs.', '["design","presentations"]'::jsonb, '["Affiches","Canva"]'::jsonb, '[]'::jsonb, '{"student":"verified"}'::jsonb, '{}'::jsonb, false),
  ('u_yacine_m', '661000002', 'Yacine Merabet', 'Alger', 'Étudiant en design, montage vidéo et retouche photo.', '["design","photoVideo"]'::jsonb, '["Premiere Pro"]'::jsonb, '[]'::jsonb, '{"id":"verified"}'::jsonb, '{}'::jsonb, false),
  ('u_lina', '661000003', 'Lina Bouzid', 'Alger', 'Rédaction et traduction français, arabe et anglais.', '["writing","translation"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '{"student":"verified"}'::jsonb, '{}'::jsonb, false),
  ('u_amine', '661000004', 'Amine Khelifi', 'Alger', 'Cours de soutien en mathématiques et en physique.', '["tutoring"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '{"student":"verified","id":"verified"}'::jsonb, '{}'::jsonb, false),
  ('u_karim', '661000005', 'Karim Hadj', 'Alger', 'Développeur web, je dépanne aussi les ordinateurs.', '["techCode","presentations"]'::jsonb, '["Flutter","Excel"]'::jsonb, '[]'::jsonb, '{"student":"verified"}'::jsonb, '{}'::jsonb, false),
  ('u_sarah', '661000006', 'Sarah Hadj', 'Alger', 'Développeuse full-stack, je crée aussi des maquettes.', '["techCode","design"]'::jsonb, '["Figma","React"]'::jsonb, '[]'::jsonb, '{}'::jsonb, '{}'::jsonb, false),
  ('u_nadia', '661000007', 'Nadia Cherif', 'Oran', 'Photographe, reportages et portraits.', '["photoVideo","writing"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '{"student":"verified"}'::jsonb, '{}'::jsonb, false)
on conflict do nothing;

insert into public.tasks (id, owner_id, title, description, category, budget, deadline, mode, created_at, status, assigned_provider_id, provider_marked_done, city, direct_request_to_id) values
  ('t_history_0', 'u_lina', 'Affiche pour le club de lecture', 'Affiche pour le club de lecture', 'design', 3000, 1794338293020, 'remote', 1793906293020, 'completed', 'u_amina', true, null, null),
  ('t_history_1', 'u_amine', 'Présentation pour un exposé', 'Présentation pour un exposé', 'presentations', 2500, 1795202293020, 'remote', 1794770293020, 'completed', 'u_amina', true, null, null),
  ('t_history_2', 'u_lina', 'Mise en forme d''un tableau Excel', 'Mise en forme d''un tableau Excel', 'techCode', 2000, 1794770293020, 'remote', 1794338293020, 'completed', 'u_karim', true, null, null),
  ('t_history_3', 'u_amina', 'Montage d''une vidéo de présentation', 'Montage d''une vidéo de présentation', 'photoVideo', 4000, 1795634293020, 'remote', 1795202293020, 'completed', 'u_yacine_m', true, null, null),
  ('t_history_4', 'u_karim', 'Maquette d''une application mobile', 'Maquette d''une application mobile', 'design', 6000, 1793474293020, 'remote', 1793042293020, 'completed', 'u_sarah', true, null, null),
  ('t_history_5', 'u_me', 'Traduction d''un résumé de mémoire', 'Traduction d''un résumé de mémoire', 'translation', 2500, 1793906293020, 'remote', 1793474293020, 'completed', 'u_lina', true, null, null),
  ('t_history_6', 'u_sarah', 'Traduction d''une brochure', 'Traduction d''une brochure', 'translation', 3000, 1795375093020, 'remote', 1794943093020, 'completed', 'u_me', true, null, null),
  ('t_history_7', 'u_nadia', 'Logo pour un atelier photo', 'Logo pour un atelier photo', 'design', 3500, 1795029493020, 'remote', 1794597493020, 'completed', 'u_me', true, null, null),
  ('t_poster', 'u_me', 'Créer une affiche pour un club', 'Affiche A3 pour le festival du club de cinéma : titre, date et lieu. Format PDF prêt à imprimer.', 'design', 3000, 1797202800000, 'remote', 1796923093020, 'open', null, false, 'Alger', null),
  ('t_translate', 'u_me', 'Traduire un document en français', 'Document de 4 pages à traduire de l''arabe vers le français, mise en page conservée.', 'translation', 2000, 1797375600000, 'remote', 1796843893020, 'open', null, false, null, null),
  ('t_tutoring', 'u_me', 'Soutien en mathématiques', 'Deux heures de soutien pour préparer un examen de probabilités, dans un lieu public.', 'tutoring', 1500, 1797548400000, 'inPerson', 1796757493020, 'open', null, false, 'Alger', null),
  ('t_slides', 'u_me', 'Présentation pour le club', 'Diaporama de 10 diapositives pour la réunion annuelle du club.', 'presentations', 4000, 1797116400000, 'remote', 1796584693020, 'assigned', 'u_yacine_m', false, 'Alger', null),
  ('t_logo', 'u_me', 'Logo pour une association', 'Logo simple, en deux couleurs, pour une association de quartier.', 'design', 5000, 1796757493020, 'remote', 1796152693020, 'completed', 'u_amina', true, null, null),
  ('t_photos', 'u_lina', 'Retoucher 20 photos de mariage', 'Retouche légère (lumière et couleurs) de 20 photos, livraison en JPEG.', 'photoVideo', 6000, 1797289200000, 'remote', 1796929093020, 'open', null, false, null, null),
  ('t_video', 'u_yacine_m', 'Montage d''un reportage de 3 minutes', 'Montage simple à partir de rushes fournis, avec titres et musique libre de droits.', 'photoVideo', 4500, 1797462000000, 'remote', 1796926693020, 'open', null, false, null, null),
  ('t_pc', 'u_amine', 'Réparer un ordinateur portable lent', 'Nettoyage et réinstallation de Windows, sur place.', 'techCode', 2500, 1797030000000, 'inPerson', 1796919493020, 'open', null, false, 'Alger', null),
  ('t_cv', 'u_lina', 'Rédiger un CV en français', 'Mise en forme et rédaction d''un CV d''une page pour un étudiant en fin de cycle.', 'writing', 1000, 1797634800000, 'remote', 1796833093020, 'open', null, false, null, null),
  ('t_oran_photos', 'u_nadia', 'Photographier un événement associatif', 'Couverture photo d''une soirée de deux heures, 30 photos retouchées.', 'photoVideo', 7000, 1797721200000, 'inPerson', 1796750293020, 'open', null, false, 'Oran', null),
  ('t_notice', 'u_lina', 'Traduire une notice technique', 'Notice de 6 pages à traduire de l''anglais vers le français.', 'translation', 3500, 1797116400000, 'remote', 1796671093020, 'assigned', 'u_me', false, null, null),
  ('t_direct', 'u_karim', 'Refonte visuelle d''un diaporama PDF', 'Reprendre un diaporama existant de 12 diapositives pour une présentation devant des investisseurs.', 'presentations', 5000, 1797375600000, 'remote', 1796928793020, 'open', null, false, null, 'u_me'),
  ('t_flyer', 'u_me', 'Flyers pour une journée portes ouvertes', 'Deux flyers A5 recto-verso, fichiers prêts à imprimer pour la journée portes ouvertes du club.', 'design', 3500, 1797030000000, 'remote', 1796498293020, 'assigned', 'u_amina', true, null, null),
  ('t_cancelled', 'u_me', 'Retoucher cinq portraits', 'Retouche légère de cinq portraits pour un dossier de candidature.', 'photoVideo', 2000, 1796943600000, 'remote', 1796411893020, 'cancelled', null, false, null, null),
  ('t_resume', 'u_lina', 'Traduire un résumé en anglais', 'Résumé de deux pages à traduire du français vers l''anglais.', 'translation', 2500, 1796943600000, 'remote', 1796498293020, 'assigned', 'u_me', true, null, null),
  ('t_taken', 'u_karim', 'Visuels pour les réseaux sociaux', 'Cinq visuels carrés pour la page Instagram d''un club étudiant.', 'design', 3500, 1797289200000, 'remote', 1796584693020, 'assigned', 'u_sarah', false, null, null),
  ('t_menu', 'u_nadia', 'Traduire un menu de restaurant', 'Menu d''une page à traduire du français vers l''arabe, mise en page conservée.', 'translation', 1800, 1797202800000, 'remote', 1796908693020, 'open', null, false, null, null),
  ('t_banner', 'u_karim', 'Bannière pour un événement étudiant', 'Bannière web 1200 x 400 pour annoncer une soirée d''intégration.', 'design', 2500, 1797375600000, 'remote', 1796912293020, 'open', null, false, null, null),
  ('t_contract', 'u_lina', 'Traduire un contrat de location', 'Contrat de trois pages à traduire de l''arabe vers le français.', 'translation', 3000, 1797548400000, 'remote', 1796843893020, 'open', null, false, null, null)
on conflict do nothing;

insert into public.applications (id, task_id, applicant_id, message, created_at, status) values
  ('a_poster_amina', 't_poster', 'u_amina', 'Je crée des affiches pour les clubs. Je peux réaliser votre visuel cette semaine.', 1796929393020, 'pending'),
  ('a_poster_yacine_m', 't_poster', 'u_yacine_m', 'Étudiant en design, je vous propose une affiche claire et prête à imprimer.', 1796926693020, 'pending'),
  ('a_translate_lina', 't_translate', 'u_lina', 'Traductrice arabe-français, je peux livrer sous trois jours.', 1796912293020, 'pending'),
  ('a_translate_nadia', 't_translate', 'u_nadia', 'Je traduis régulièrement des documents administratifs.', 1796901493020, 'pending'),
  ('a_tutoring_amine', 't_tutoring', 'u_amine', 'Je donne des cours de maths depuis deux ans, disponible cette semaine.', 1796923093020, 'pending'),
  ('a_slides_yacine_m', 't_slides', 'u_yacine_m', 'Je prépare votre présentation avec un design soigné.', 1796588293020, 'accepted'),
  ('a_notice_me', 't_notice', 'u_me', 'Je peux traduire la notice sous trois jours.', 1796678293020, 'accepted'),
  ('a_menu_me', 't_menu', 'u_me', 'Je traduis régulièrement entre le français et l''arabe.', 1796915893020, 'pending'),
  ('a_taken_me', 't_taken', 'u_me', 'Étudiant en informatique, je fais aussi du design.', 1796584693020, 'notSelected'),
  ('a_taken_sarah', 't_taken', 'u_sarah', 'Je peux livrer les cinq visuels en deux jours.', 1796591893020, 'accepted'),
  ('a_resume_me', 't_resume', 'u_me', 'Je peux traduire ce résumé dans la journée.', 1796498293020, 'accepted'),
  ('a_flyer_amina', 't_flyer', 'u_amina', 'Je réalise vos flyers avec un style adapté au club.', 1796498293020, 'accepted')
on conflict do nothing;

insert into public.reviews (id, task_id, author_id, target_id, target_role, rating, comment, created_at, task_title) values
  ('r_t_history_0_p', 't_history_0', 'u_lina', 'u_amina', 'asProvider', 5, 'Très belle affiche, livrée en avance. Merci !', 1794424693020, 'Affiche pour le club de lecture'),
  ('r_t_history_0_c', 't_history_0', 'u_amina', 'u_lina', 'asClient', 5, '', 1794424693020, 'Affiche pour le club de lecture'),
  ('r_t_history_1_p', 't_history_1', 'u_amine', 'u_amina', 'asProvider', 5, 'Travail soigné et communication claire.', 1795288693020, 'Présentation pour un exposé'),
  ('r_t_history_1_c', 't_history_1', 'u_amina', 'u_amine', 'asClient', 4, '', 1795288693020, 'Présentation pour un exposé'),
  ('r_t_history_2_p', 't_history_2', 'u_lina', 'u_karim', 'asProvider', 4, 'Rapide et efficace.', 1794856693020, 'Mise en forme d''un tableau Excel'),
  ('r_t_history_2_c', 't_history_2', 'u_karim', 'u_lina', 'asClient', 5, '', 1794856693020, 'Mise en forme d''un tableau Excel'),
  ('r_t_history_3_p', 't_history_3', 'u_amina', 'u_yacine_m', 'asProvider', 4, 'Bon montage, quelques retouches demandées.', 1795720693020, 'Montage d''une vidéo de présentation'),
  ('r_t_history_3_c', 't_history_3', 'u_yacine_m', 'u_amina', 'asClient', 5, '', 1795720693020, 'Montage d''une vidéo de présentation'),
  ('r_t_history_4_p', 't_history_4', 'u_karim', 'u_sarah', 'asProvider', 5, 'Maquette claire, très professionnelle.', 1793560693020, 'Maquette d''une application mobile'),
  ('r_t_history_4_c', 't_history_4', 'u_sarah', 'u_karim', 'asClient', 5, '', 1793560693020, 'Maquette d''une application mobile'),
  ('r_t_history_5_p', 't_history_5', 'u_me', 'u_lina', 'asProvider', 5, 'Traduction fidèle et soignée.', 1793992693020, 'Traduction d''un résumé de mémoire'),
  ('r_t_history_5_c', 't_history_5', 'u_lina', 'u_me', 'asClient', 5, 'Client clair et ponctuel.', 1793992693020, 'Traduction d''un résumé de mémoire'),
  ('r_t_history_6_p', 't_history_6', 'u_sarah', 'u_me', 'asProvider', 5, 'Traduction rapide et très bien faite.', 1795461493020, 'Traduction d''une brochure'),
  ('r_t_history_6_c', 't_history_6', 'u_me', 'u_sarah', 'asClient', 4, '', 1795461493020, 'Traduction d''une brochure'),
  ('r_t_history_7_p', 't_history_7', 'u_nadia', 'u_me', 'asProvider', 4, 'Logo propre, deux retouches demandées.', 1795115893020, 'Logo pour un atelier photo'),
  ('r_t_history_7_c', 't_history_7', 'u_me', 'u_nadia', 'asClient', 5, '', 1795115893020, 'Logo pour un atelier photo'),
  ('r_logo_amina', 't_logo', 'u_amina', 'u_me', 'asClient', 5, 'Client clair, cahier des charges précis.', 1796858293020, 'Logo pour une association')
on conflict do nothing;

insert into public.messages (id, task_id, sender_id, text, sent_at) values
  ('m_1', 't_slides', 'u_me', 'Bonjour ! Pouvez-vous commencer par le plan ?', 1796919493020),
  ('m_2', 't_slides', 'u_yacine_m', 'Bonjour, oui, je vous envoie le plan ce soir.', 1796920693020),
  ('m_3', 't_slides', 'u_yacine_m', 'Je peux aussi ajouter une diapositive de conclusion.', 1796928493020)
on conflict do nothing;

insert into public.notifications (id, user_id, type, created_at, task_id, task_title, actor_name, is_read) values
  ('n_1', 'u_me', 'newApplication', 1796929993020, 't_poster', 'Créer une affiche pour un club', 'Amina Belkacem', false),
  ('n_2', 'u_me', 'directRequest', 1796928793020, 't_direct', 'Refonte visuelle d''un diaporama PDF', 'Karim Hadj', false),
  ('n_3', 'u_me', 'reviewReminder', 1796843893020, 't_logo', 'Logo pour une association', 'Amina Belkacem', false),
  ('n_4', 'u_me', 'deadlineReminder', 1796836693020, 't_slides', 'Présentation pour le club', null, true),
  ('n_5', 'u_me', 'taskMarkedDone', 1796919493020, 't_flyer', 'Flyers pour une journée portes ouvertes', 'Amina Belkacem', false),
  ('n_6', 'u_me', 'applicationAccepted', 1796757493020, 't_resume', 'Traduire un résumé en anglais', 'Lina Bouzid', true),
  ('n_7', 'u_me', 'applicationNotSelected', 1796671093020, 't_taken', 'Visuels pour les réseaux sociaux', 'Karim Hadj', true)
on conflict do nothing;

commit;
