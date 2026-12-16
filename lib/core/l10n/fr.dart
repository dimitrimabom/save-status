/// French translations. Key = the English text used in the code.
/// `{name}` marks a value filled in at run time. Entries that differ only by "1" vs "{n}" are the
/// singular and plural forms.
const Map<String, String> frStrings = {
  // ---- Navigation ----
  'Status': 'Statuts',
  'Downloads': 'Téléchargements',
  'Import': 'Importer',
  'Settings': 'Paramètres',
  'Back': 'Retour',

  // ---- Common ----
  'All': 'Tout',
  'Videos': 'Vidéos',
  'Cancel': 'Annuler',
  'Delete': 'Supprimer',
  'Undo': 'Annuler',
  'View': 'Voir',
  'Retry': 'Réessayer',
  'Skip': 'Passer',
  'Save': 'Enregistrer',
  'Saved': 'Enregistré',
  'Share': 'Partager',
  'More': 'Plus',
  'Clear': 'Effacer',
  'Select': 'Sélectionner',
  'Select all': 'Tout sélectionner',
  'Cancel selection': 'Annuler la sélection',
  '1 selected': '1 sélectionné',
  '{n} selected': '{n} sélectionnés',
  'Dismiss': 'Fermer',
  'Continue': 'Continuer',
  'Refresh': 'Actualiser',
  'Info': 'Infos',
  'Previous': 'Précédent',
  'Next': 'Suivant',
  'Play': 'Lecture',
  'Pause': 'Pause',
  'Loading': 'Chargement',
  'Learn more': 'En savoir plus',
  'Name': 'Nom',
  'Size': 'Taille',
  'Type': 'Type',
  'Video': 'Vidéo',
  'Photo': 'Photo',
  'Source': 'Source',
  'Dimensions': 'Dimensions',
  'Duration': 'Durée',
  'Date saved': 'Date d’enregistrement',
  'Status date': 'Date du statut',
  'Shared': 'Partagé',
  'Files': 'Fichiers',
  'Share sheet': 'Menu Partager',
  'Export': 'Exporter',
  'Export to gallery': 'Exporter vers la galerie',
  'Exported to your gallery': 'Exporté vers votre galerie',
  'Exported {n} items to your gallery': '{n} éléments exportés vers votre galerie',
  'Allow Save Status to add to Photos in Settings.':
      'Autorisez Save Status à ajouter des photos dans les réglages.',
  'File information': 'Informations sur le fichier',
  'Pinch to zoom': 'Pincez pour zoomer',
  'This media can’t be shown': 'Ce média ne peut pas être affiché',
  'Couldn’t share this item': 'Impossible de partager cet élément',
  'Couldn’t share these items': 'Impossible de partager ces éléments',
  'Hide this status': 'Masquer ce statut',
  'Removes it from your lists. Nothing is deleted.':
      'Le retire de vos listes. Rien n’est supprimé.',
  '{when} · {i} of {total}': '{when} · {i} sur {total}',
  'Shared to Save Status': 'Partagé vers Save Status',
  'Shared photo': 'Photo partagée',
  'Shared video': 'Vidéo partagée',

  // ---- Time and units ----
  'Never': 'Jamais',
  'just now': 'à l’instant',
  '{n} min ago': 'il y a {n} min',
  '{n} h ago': 'il y a {n} h',
  'Yesterday': 'Hier',
  'Jan': 'janv.',
  'Feb': 'févr.',
  'Mar': 'mars',
  'Apr': 'avr.',
  'May': 'mai',
  'Jun': 'juin',
  'Jul': 'juil.',
  'Aug': 'août',
  'Sep': 'sept.',
  'Oct': 'oct.',
  'Nov': 'nov.',
  'Dec': 'déc.',
  'Good morning': 'Bonjour',
  'Good afternoon': 'Bon après-midi',
  'Good evening': 'Bonsoir',
  '{n} B': '{n} o',
  '{n} KB': '{n} Ko',
  '{n} MB': '{n} Mo',
  '{n} GB': '{n} Go',

  // ---- Brand ----
  'Save Status logo': 'Logo Save Status',
  'Developed by': 'Développé par',
  'Developed by Altplus': 'Développé par Altplus',
  'Keep what matters.': 'Gardez l’essentiel.',

  // ---- Toasts and dialogs ----
  'Saved to your gallery': 'Enregistré dans votre galerie',
  '{n} items saved to your gallery': '{n} éléments enregistrés dans votre galerie',
  'Saved in the app, but not in your gallery': 'Enregistré dans l’app, mais pas dans la galerie',
  'Couldn’t save 1 item': 'Impossible d’enregistrer 1 élément',
  'Couldn’t save {n} items': 'Impossible d’enregistrer {n} éléments',
  'Already saved': 'Déjà enregistré',
  'This item is already in Downloads.': 'Cet élément est déjà dans Téléchargements.',
  'This video is already in Downloads. Save another copy?':
      'Cette vidéo est déjà dans Téléchargements. Enregistrer une autre copie ?',
  'This photo is already in Downloads. Save another copy?':
      'Cette photo est déjà dans Téléchargements. Enregistrer une autre copie ?',
  'Keep both': 'Garder les deux',
  'Not enough space': 'Espace insuffisant',
  'Free at least {mb} MB to save these {n} item.':
      'Libérez au moins {mb} Mo pour enregistrer cet élément.',
  'Free at least {mb} MB to save these {n} items.':
      'Libérez au moins {mb} Mo pour enregistrer ces {n} éléments.',
  'Save photos only': 'Enregistrer les photos seulement',
  'Manage storage': 'Gérer le stockage',
  'Delete this item?': 'Supprimer cet élément ?',
  'Delete {n} items?': 'Supprimer {n} éléments ?',
  'This removes it from Save Status. The copy in your gallery is not touched.':
      'Il sera retiré de Save Status. La copie dans votre galerie n’est pas touchée.',
  'Status hidden': 'Statut masqué',
  'Hid {n} statuses': '{n} statuts masqués',
  'Looking for statuses…': 'Recherche de statuts…',

  // ---- Status screen ----
  'WhatsApp': 'WhatsApp',
  'Business': 'Business',
  '{label} {count}': '{label} {count}',
  'Sort and hidden statuses': 'Tri et statuts masqués',
  'Newest first': 'Plus récents d’abord',
  'Oldest first': 'Plus anciens d’abord',
  'Hidden statuses ({n})': 'Statuts masqués ({n})',
  '{n} new status': '{n} nouveau statut',
  '{n} new statuses': '{n} nouveaux statuts',
  'Up to date · {n} expired': 'À jour · {n} expiré(s)',
  'Already up to date': 'Déjà à jour',
  'Hide from list': 'Masquer de la liste',
  'Save 1 item': 'Enregistrer 1 élément',
  'Save {n} items': 'Enregistrer {n} éléments',
  'All statuses are hidden': 'Tous les statuts sont masqués',
  '1 hidden status. New ones will show up here.':
      '1 statut masqué. Les nouveaux apparaîtront ici.',
  '{n} hidden statuses. New ones will show up here.':
      '{n} statuts masqués. Les nouveaux apparaîtront ici.',
  'Show hidden statuses': 'Afficher les statuts masqués',
  'Nothing matches': 'Aucun résultat',
  'Try another filter.': 'Essayez un autre filtre.',
  'Try another tab.': 'Essayez un autre onglet.',
  'No statuses yet': 'Pas encore de statuts',
  'Statuses appear after you view them in WhatsApp. Watch a few, then refresh.':
      'Les statuts apparaissent après les avoir regardés dans WhatsApp. Regardez-en quelques-uns, puis actualisez.',
  'Open WhatsApp': 'Ouvrir WhatsApp',
  '{source} {kind}{saved}': '{source} {kind}{saved}',
  'video': 'vidéo',
  'photo': 'photo',
  ', saved': ', enregistré',
  'Business isn’t installed': 'Business n’est pas installé',
  'WhatsApp isn’t installed': 'WhatsApp n’est pas installé',
  'You can still browse statuses from WhatsApp.':
      'Vous pouvez toujours parcourir les statuts de WhatsApp.',
  'Install WhatsApp and view some statuses, then come back.':
      'Installez WhatsApp et regardez quelques statuts, puis revenez.',
  'Switch to WhatsApp': 'Passer à WhatsApp',
  'Check again': 'Vérifier à nouveau',
  'Access was turned off': 'L’accès a été désactivé',
  'Android removed folder access. Grant it again to keep browsing.':
      'Android a retiré l’accès au dossier. Autorisez-le à nouveau pour continuer.',
  'Grant again': 'Autoriser à nouveau',
  'Folder not found': 'Dossier introuvable',
  'WhatsApp may have moved it after an update. Pick it again.':
      'WhatsApp l’a peut-être déplacé après une mise à jour. Choisissez-le à nouveau.',
  'Select folder': 'Choisir le dossier',
  'Folder access needed': 'Accès au dossier nécessaire',
  'Allow access to the status folder. Nothing leaves your phone.':
      'Autorisez l’accès au dossier des statuts. Rien ne quitte votre téléphone.',
  'Grant access': 'Autoriser l’accès',

  // ---- Hidden statuses ----
  'Hidden statuses': 'Statuts masqués',
  'Restored 1 status': '1 statut restauré',
  'Restored {n} statuses': '{n} statuts restaurés',
  'Restore all': 'Tout restaurer',
  'Restore': 'Restaurer',
  'Nothing hidden': 'Rien de masqué',
  'Press and hold a status, then choose the eye icon to hide it from your list.':
      'Appuyez longuement sur un statut, puis choisissez l’icône œil pour le masquer de votre liste.',
  'Tap statuses to select them, then Restore. Hidden statuses are only removed from this app’s lists: they stay in WhatsApp until it expires them (about 24 hours).':
      'Touchez des statuts pour les sélectionner, puis Restaurer. Les statuts masqués sont seulement retirés des listes de l’application : ils restent dans WhatsApp jusqu’à leur expiration (environ 24 heures).',
  'Hidden {source} {kind}': '{source} {kind} masqué',

  // ---- Downloads ----
  '{n} saved · {size} on this phone': '{n} enregistrés · {size} sur ce téléphone',
  '1 saved · {size} on this phone': '1 enregistré · {size} sur ce téléphone',
  'Sort and view': 'Tri et affichage',
  'Sort by date saved': 'Trier par date d’enregistrement',
  'Sort by date of status': 'Trier par date du statut',
  'Sort by size': 'Trier par taille',
  'Grid view': 'Vue grille',
  'List view': 'Vue liste',
  'Nothing saved yet': 'Rien d’enregistré pour le moment',
  'Tap Save on any status to keep it here, even after it expires.':
      'Touchez Enregistrer sur un statut pour le garder ici, même après son expiration.',
  'Explore statuses': 'Parcourir les statuts',
  'Import media': 'Importer des médias',

  // ---- Import (iOS) ----
  'Nothing imported yet': 'Rien d’importé pour le moment',
  'Share a photo or video to Save Status, or pick one from Photos or Files.':
      'Partagez une photo ou une vidéo vers Save Status, ou choisissez-en une dans Photos ou Fichiers.',
  'Import from Photos': 'Importer depuis Photos',
  'How it works': 'Comment ça marche',
  'ADD FROM': 'AJOUTER DEPUIS',
  '1 item from the share sheet': '1 élément depuis le menu Partager',
  '{n} items from the share sheet': '{n} éléments depuis le menu Partager',
  'Photos & Videos': 'Photos et vidéos',
  'Pick from your library': 'Choisir dans votre photothèque',
  'iCloud Drive, On My iPhone and more': 'iCloud Drive, Sur mon iPhone et plus',
  'iPhone doesn’t let apps read WhatsApp’s storage. Statuses arrive only when you share or import them.':
      'L’iPhone ne permet pas aux apps de lire le stockage de WhatsApp. Les statuts n’arrivent que lorsque vous les partagez ou les importez.',
  'Recent imports': 'Imports récents',
  'See all': 'Tout voir',
  'In any app, tap Share and pick Save Status to send media here.':
      'Dans n’importe quelle app, touchez Partager puis choisissez Save Status pour envoyer des médias ici.',
  'Couldn’t open the photo picker': 'Impossible d’ouvrir le sélecteur de photos',
  'Couldn’t open the file picker': 'Impossible d’ouvrir le sélecteur de fichiers',
  'Add your statuses': 'Ajoutez vos statuts',
  'Not now': 'Pas maintenant',
  'iPhone keeps WhatsApp’s files private, so Save Status can’t browse them. Instead, you send media here in a few taps.':
      'L’iPhone garde les fichiers de WhatsApp privés, donc Save Status ne peut pas les parcourir. À la place, vous envoyez les médias ici en quelques touches.',
  'Find the status in WhatsApp': 'Trouvez le statut dans WhatsApp',
  'Open the photo or video and use Share or Save where WhatsApp offers it.':
      'Ouvrez la photo ou la vidéo et utilisez Partager ou Enregistrer là où WhatsApp le propose.',
  'Send it to Save Status': 'Envoyez-le vers Save Status',
  'In the share sheet tap Save Status. Not listed? Scroll the app row and tap More to turn it on.':
      'Dans le menu Partager, touchez Save Status. Absent ? Faites défiler la rangée d’apps et touchez Plus pour l’activer.',
  'Or import it here': 'Ou importez-le ici',
  'Already in Photos or Files? Pick it straight from Save Status.':
      'Déjà dans Photos ou Fichiers ? Choisissez-le directement depuis Save Status.',
  'Choose ': 'Choisissez ',
  'Limited Access': 'Accès limité',
  ' to share only the items you pick.': ' pour ne partager que les éléments choisis.',
  'Browse Files': 'Parcourir les fichiers',

  // ---- Connect sources ----
  'That folder doesn’t hold statuses': 'Ce dossier ne contient pas de statuts',
  'Pick the .Statuses folder that Android opens for you.':
      'Choisissez le dossier .Statuses qu’Android vous ouvre.',
  'Pick again': 'Choisir à nouveau',
  'Connect sources': 'Connecter les sources',
  'Save Status shows statuses that WhatsApp already keeps on this phone. Pick each folder once and Android remembers your choice.':
      'Save Status affiche les statuts que WhatsApp garde déjà sur ce téléphone. Choisissez chaque dossier une fois et Android retient votre choix.',
  'I’ll do this later': 'Je le ferai plus tard',
  'Connected · 1 status': 'Connecté · 1 statut',
  'Connected · {n} statuses': 'Connecté · {n} statuts',
  'Not connected': 'Non connecté',
  'Change folder': 'Changer de dossier',
  'Disconnect': 'Déconnecter',
  'How folder access works': 'Comment fonctionne l’accès au dossier',
  'Tap ': 'Touchez ',
  '. Android opens its folder picker.': '. Android ouvre son sélecteur de dossier.',
  'The ': 'Le dossier ',
  ' folder is already selected for you.': ' est déjà sélectionné pour vous.',
  'Use this folder': 'Utiliser ce dossier',
  ', then ': ', puis ',
  'Allow': 'Autoriser',

  // ---- Onboarding / welcome / splash ----
  'Discover statuses': 'Découvrez les statuts',
  'Save what you love': 'Gardez ce que vous aimez',
  'Everything in one place': 'Tout au même endroit',
  'Bring in photos and videos from WhatsApp and other apps, and keep them in one clean gallery.':
      'Importez des photos et des vidéos depuis WhatsApp et d’autres apps, et gardez-les dans une galerie propre.',
  'See photos and videos from your WhatsApp and WhatsApp Business statuses in one clean gallery.':
      'Voyez les photos et vidéos de vos statuts WhatsApp et WhatsApp Business dans une galerie propre.',
  'Keep any photo or video with one tap. Saved copies stay even after the status expires.':
      'Gardez n’importe quelle photo ou vidéo d’une touche. Les copies enregistrées restent même après l’expiration du statut.',
  'Your saved media is sorted by type, always one tap away.':
      'Vos médias enregistrés sont triés par type, toujours à une touche.',
  'Step {n} of 3': 'Étape {n} sur 3',
  'Media is processed on your phone. Nothing is uploaded.':
      'Les médias sont traités sur votre téléphone. Rien n’est envoyé.',
  'Get started': 'Commencer',
  'Welcome to Save Status': 'Bienvenue sur Save Status',
  'Add photos and videos from WhatsApp and other apps to keep them in one clean gallery.':
      'Ajoutez des photos et des vidéos depuis WhatsApp et d’autres apps pour les garder dans une galerie propre.',
  'Connect a source to see statuses already on this phone.':
      'Connectez une source pour voir les statuts déjà présents sur ce téléphone.',

  // ---- Settings ----
  'Follow system': 'Suivre le système',
  'Light': 'Clair',
  'Dark': 'Sombre',
  'Connected': 'Connecté',
  'Off': 'Désactivé',
  'General': 'Général',
  'Language': 'Langue',
  'System default': 'Langue du téléphone',
  'English': 'English',
  'Français': 'Français',
  'Appearance': 'Apparence',
  'Theme': 'Thème',
  'Notifications': 'Notifications',
  'Not used on iPhone': 'Non utilisées sur iPhone',
  'New statuses after each scan': 'Nouveaux statuts après chaque analyse',
  'Notifications are turned off for Save Status in system settings.':
      'Les notifications de Save Status sont désactivées dans les réglages du système.',
  'Sources': 'Sources',
  '.Statuses folder': 'Dossier .Statuses',
  '.Statuses folder · scanned {when}': 'Dossier .Statuses · analysé {when}',
  'Grant folder access to show Business statuses':
      'Autorisez l’accès au dossier pour afficher les statuts Business',
  'None hidden': 'Aucun masqué',
  '{n} hidden · tap to restore': '{n} masqués · touchez pour restaurer',
  'Live updates': 'Mises à jour en direct',
  'New statuses appear as soon as they arrive':
      'Les nouveaux statuts apparaissent dès leur arrivée',
  'Photos access': 'Accès aux photos',
  'Limited · only the items you pick': 'Limité · seulement les éléments choisis',
  'Save Status only sees the photos and videos you choose. To change what it can add to your library, open Settings › Save Status › Photos.':
      'Save Status ne voit que les photos et vidéos que vous choisissez. Pour changer ce qu’il peut ajouter à votre photothèque, ouvrez Réglages › Save Status › Photos.',
  'Share extension': 'Extension de partage',
  'Ask each time': 'Demander à chaque fois',
  'Data & privacy': 'Données et confidentialité',
  'Storage': 'Stockage',
  '{size} used by saved media': '{size} utilisés par les médias enregistrés',
  'Privacy policy': 'Politique de confidentialité',
  'On-device storage': 'Stockage sur l’appareil',
  'Local storage': 'Stockage local',
  'Media never leaves this phone': 'Les médias ne quittent jamais ce téléphone',
  'Application': 'Application',
  'About Save Status': 'À propos de Save Status',
  'Version {v} ({b})': 'Version {v} ({b})',
  'Support': 'Assistance',
  'Help center and contact': 'Centre d’aide et contact',
  'Rate on the App Store': 'Noter sur l’App Store',
  'Rate the app': 'Noter l’application',
  'Opens the App Store': 'Ouvre l’App Store',
  'Opens Google Play': 'Ouvre Google Play',
  'The store page will open here once Save Status is published.':
      'La page du store s’ouvrira ici une fois Save Status publié.',
  'Save Status is an independent app and is not affiliated with WhatsApp or Meta.':
      'Save Status est une application indépendante, non affiliée à WhatsApp ni à Meta.',
  'More languages are coming': 'D’autres langues arrivent',

  // ---- Storage ----
  'photos': 'photos',
  'videos': 'vidéos',
  'Deleted {n} {label}': '{n} {label} supprimé(s)',
  '{label} · {n}': '{label} · {n}',
  'Clear cache': 'Vider le cache',
  'Removes thumbnails and temporary files. Saved media is not touched.':
      'Supprime les miniatures et les fichiers temporaires. Les médias enregistrés ne sont pas touchés.',
  'Cache cleared': 'Cache vidé',
  'Delete all photos': 'Supprimer toutes les photos',
  'Delete all videos': 'Supprimer toutes les vidéos',
  '{n} saved · {size}': '{n} enregistrés · {size}',

  // ---- Info ----
  'Nothing leaves your phone': 'Rien ne quitte votre téléphone',
  'Save Status has no account, no backend and no analytics. The photos and videos you save or import stay on this device.':
      'Save Status n’a ni compte, ni serveur, ni statistiques. Les photos et vidéos que vous enregistrez ou importez restent sur cet appareil.',
  'What the app reads': 'Ce que l’application lit',
  'On Android, only the status folders you pick yourself with the system folder picker, plus the files you choose to import. On iPhone, only what you share to the app or pick from Photos or Files.':
      'Sur Android, uniquement les dossiers de statuts que vous choisissez vous-même avec le sélecteur de dossier du système, plus les fichiers que vous importez. Sur iPhone, uniquement ce que vous partagez vers l’app ou choisissez dans Photos ou Fichiers.',
  'What the app stores': 'Ce que l’application stocke',
  'Saved copies, small thumbnails and your settings, all in the app’s private storage. You can clear the cache or delete saved media at any time in Settings › Storage.':
      'Les copies enregistrées, de petites miniatures et vos réglages, le tout dans le stockage privé de l’application. Vous pouvez vider le cache ou supprimer les médias à tout moment dans Paramètres › Stockage.',
  'Network': 'Réseau',
  'The app does not upload anything. It only opens a web page when you ask for the privacy policy, support or a store page.':
      'L’application n’envoie rien. Elle n’ouvre une page web que lorsque vous demandez la politique de confidentialité, l’assistance ou une page de store.',
  'Everything you save goes to your phone’s gallery, and Save Status keeps its own copy for the Downloads page. Removing an item from Downloads deletes only that copy.':
      'Tout ce que vous enregistrez va dans la galerie du téléphone, et Save Status en garde une copie pour la page Téléchargements. Retirer un élément des Téléchargements supprime seulement cette copie.',
  'Original statuses': 'Statuts d’origine',
  'A status shown in the Status tab is only a reference to a file WhatsApp keeps. It can disappear at any time, which is why saving makes a copy.':
      'Un statut affiché dans l’onglet Statuts n’est qu’une référence à un fichier que WhatsApp garde. Il peut disparaître à tout moment, c’est pourquoi enregistrer en fait une copie.',
  'Save Status finds statuses, keeps the ones that matter and helps you find them again later. Fast, private, offline.':
      'Save Status trouve les statuts, garde ceux qui comptent et vous aide à les retrouver plus tard. Rapide, privé, hors ligne.',
  'Independent app': 'Application indépendante',
  'I can’t see any statuses': 'Je ne vois aucun statut',
  'Open Connect sources, grant access to each .Statuses folder once, then pull to refresh. Statuses appear after you view them in WhatsApp.':
      'Ouvrez Connecter les sources, autorisez l’accès à chaque dossier .Statuses une fois, puis tirez pour actualiser. Les statuts apparaissent après les avoir regardés dans WhatsApp.',
  'Android removed folder access, usually after clearing app data or an update. Grant it again from Connect sources.':
      'Android a retiré l’accès au dossier, généralement après un effacement des données ou une mise à jour. Autorisez-le à nouveau depuis Connecter les sources.',
  'Contact': 'Contact',
  'Support details will be listed here once the owner publishes the support address. Browsing and saving always work offline.':
      'Les coordonnées de l’assistance seront indiquées ici dès que le propriétaire publiera l’adresse. Parcourir et enregistrer fonctionnent toujours hors ligne.',

  // ---- Notifications ----
  'New statuses': 'Nouveaux statuts',
  'Tells you when a scan finds new statuses.':
      'Vous prévient quand une analyse trouve de nouveaux statuts.',
};
