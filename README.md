# HG 5 دقائق / HG 5 min

Révision **Histoire-Géographie 3AS / BAC Algérie**. Sessions de 5 minutes, arabe d’abord, **sans compte**, progression **SQLite locale**.

- **Pas une PWA.** Application Flutter → APK Android.
- **Pas de Play Store / App Store** en v1. Distribution = [GitHub Releases](https://github.com/mdany011-stack/hg-bac-5min/releases) + [site vitrine](https://teal-thekla-20.tiiny.site/).
- **Pas d’IPA** sur le site. iOS plus tard.

Éditeur : **Mohamed Cherif Mehi DANI** ([mdany011-stack](https://github.com/mdany011-stack)).

Ceci n’est **pas** un document officiel du MEN / ONPS / ONEC.

## Contenu v1 (~110 cartes)

1. Histoire — **Algérie 1945–1989** (conscience nationale → révolution → État → diplomatie)
2. Géographie — **puissances économiques** (États-Unis, UE, Asie de l’Est / Sud-Est)

Formulations originales. Faits publics (dates, acteurs, indicateurs). Pas de scan de manuel, pas de sujet ONEC collé.

## Lancer en local

```bash
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

APK principal (téléphones 64 bits, le bouton du site) : `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`  
Anciens 32 bits : `app-armeabi-v7a-release.apk`

v1.0.0 local SHA-256 (arm64) : `6cef5e04c6fd0f6a1920aa6f2f131eb06b24d7b27876053339086f71110e07e4`

### Signature

Sans `android/key.properties`, Flutter signe le **release avec la clé debug** (suffisant pour un sideload v1, pas pour une MAJ “propre” à long terme).

Pour une clé stable :

1. `keytool -genkey -v -keystore upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Copier `android/key.properties.example` → `android/key.properties` (ne pas committer)
3. Rebuilder

## AdMob

IDs **test** Google. Voir [ADMOB.md](ADMOB.md).

## Site

**En ligne (HTTP 200, `text/html`) :** https://teal-thekla-20.tiiny.site/

Miroir GitHub : `index.html` + `privacy.html` à la **racine** du dépôt et dans `docs/`.

L’URL GitHub Pages prévue, https://mdany011-stack.github.io/hg-bac-5min/ , reste **404**. Le GitHub App / `GITHUB_TOKEN` ne peut pas créer un site Pages (`403 Resource not accessible by integration` sur `POST /repos/.../pages`, pas de PAT). Pour l’activer (une fois) :

1. https://github.com/mdany011-stack/hg-bac-5min/settings/pages
2. **Build and deployment → Source :** Deploy from a branch
3. **Branch :** `main` · **Folder :** `/` (racine) → Save

Ensuite le workflow `.github/workflows/pages.yml` pourra déployer `docs/`.
