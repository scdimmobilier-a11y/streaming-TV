# StreamTV — streaming TV gratuit (Flutter + Media3 + iptv-org)

- **UI** : Flutter Material 3, thème sombre, recherche, filtres par catégorie, choix du pays, favoris persistants.
- **Lecture** : `video_player` (sur Android, moteur ExoPlayer / AndroidX Media3) — HLS (.m3u8), DASH, MP4, MPEG-TS ; en-têtes User-Agent/Referer des playlists respectés.
- **Catalogue** : playlists publiques iptv-org (`index.m3u`, `countries/xx.m3u`), cache local 12 h + mode hors-ligne.
- **Lecteur** : plein écran immersif, zapping (boutons ou swipe), recadrage, rotation, écran maintenu allumé.

## Obtenir l'APK sans rien installer
1. Créez un dépôt GitHub et poussez ce dossier sur `main`.
2. Onglet **Actions → Build APK** : l'APK (arm64, armeabi-v7a, x86_64) est dans les artefacts (~5 min).

## Build local
```bash
flutter create --platforms=android --org com.cybermind --project-name streamtv .
bash tool/patch_android.sh
flutter pub get
flutter build apk --release --split-per-abi
```
Pour le Play Store, signez avec votre keystore (`android/key.properties`) et utilisez `flutter build appbundle`.

## Remarques
Les flux viennent de sources publiques référencées par iptv-org ; certains peuvent être hors ligne ou géo-restreints. L'application n'héberge aucun contenu.
