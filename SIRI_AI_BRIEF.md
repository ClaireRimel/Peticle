# Brief : Peticle × Siri AI (iOS 27.3)

## Cadre
- Talk de Claire : « Who Let the App Intents Out », qui passe de 30 à 40 min. Le nouveau chapitre « Off the leash » porte sur le Siri AI Developer Preview.
- Peticle est l'app de démo du talk (balades de chien, 20+ App Intents). Toutes les démos sont filmées en vidéo sur un iPhone avec un compte US.
- Branche : `siri-ai`. Xcode : 27.3 beta dans `/Users/claire/Downloads/Xcode-beta.app` (Swift 6.4, SDK iOS 27.3).

## Pourquoi
- Avant, Siri n'exécutait une action que via une **phrase App Shortcut** (rigide : nom de l'app, 1 paramètre, 10 max) ou un **domaine App Schema** (notes, photos…). Il n'y a pas de domaine `.dog`.
- iOS 27.3 (Siri AI Developer Preview) : avec `@AppIntent(.tool)`, Siri lit le titre et les descriptions des intents et les appelle lui-même en langage naturel. Les **App Skills** (`SKILL.md`) lui expliquent comment les enchaîner.

## But
Montrer dans Peticle chaque nouveauté avec un cas concret, filmable :
1. Tools : « Start a 45-minute walk in Peticle », « Stop the walk » sans nom d'app pendant la Live Activity.
2. Entité générable : « Show my wonderful walks longer than 30 minutes last week in Peticle », puis « and rate the last one good ».
3. App Skill : « I'm taking Alfie out » → « We're back, it was wonderful, he met a new friend » (stop, note de qualité, ajout à la fiche du chien).
4. Récit « One action, one intent » : supprimer les doublons pour que Siri n'hésite pas.

## Déjà fait (3 commits sur `siri-ai`)
- Doublons supprimés : `StartDogWalkWithDailyGoalIntent` (fusionné dans `StartDogWalkIntent`, `goal: Duration?` : sans valeur, objectif quotidien), `StopAndRateWalkIntent` (+ son App Shortcut), `AddWalkQualityLatestActivityIntent`, `EditDurationThenQualityIntent`. **Ne pas les remettre.**
- `@AppIntent(.tool)` sur : StartDogWalk, StopDogWalk, AddWalk, UpdateWalkQuality, EditDuration, DeleteWalk, SeeLatestActivity, CheckDailyGoal, WalkingRecommendation, SetDailyWalkGoal, AddDog, RemoveDog, RateWalks, FindWalks.
- `description:` sur les paramètres des tools et sur les `@Property` de `DogEntity` / `DogWalkEntryEntity`.
- Nouveau `Peticle/Intents/App Intents/FindWalksIntent.swift` : `WalkFilter` (`@AppEntity(.generable)`, `TransientAppEntity`), `FindWalksIntent`, et `DogWalkEntryEntity: Transferable`.
- `Peticle/Skills.skillsbundle/Skills/{walk-session,daily-check-in,review-walks}/SKILL.md`.
- `IPHONEOS_DEPLOYMENT_TARGET = 27.3`.
- Ce code a été écrit sans compilateur : **la build n'a jamais été lancée**.

## À faire maintenant
1. Builder avec la beta et corriger les erreurs **sans changer le comportement des intents** :
   `DEVELOPER_DIR=/Users/claire/Downloads/Xcode-beta.app/Contents/Developer xcodebuild -project Peticle.xcodeproj -scheme Peticle -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`
2. Points à risque :
   - signature exacte de `@Property(title:description:indexingKey:)` et de `@AppIntent(.tool)` sur un `LiveActivityIntent`, `SetValueIntent` ou `DeleteIntent` ;
   - `WalkQuality` (AppEnum) et les types optionnels acceptés ou non dans une entité `.generable` ;
   - `Skills.skillsbundle` créé à la main : vérifier qu'Xcode le reconnaît et le copie dans les ressources de l'app ; sinon le recréer via File › New › File from Template › Skills Bundle et y déplacer les 3 `SKILL.md`.
3. Faire un commit par correction, avec un message clair.

## Contraintes
- **Ne pas toucher** aux modifications non commitées de Claire : `ShowDogIntent.swift` (étape de démo volontairement « dépouillée »), les `.xcstrings`, la ligne `fr` de `knownRegions` dans le pbxproj, les fichiers `xcuserdata`.
- Une action = un intent : si deux intents peuvent répondre à la même phrase, Siri hésite.
- Dans les `SKILL.md`, désigner les tools par ce qu'ils font (« the stop walk tool »), jamais par le nom Swift. Frontmatter limité à `name` et `description`, `name` = nom du dossier, corps ≤ 10 000 caractères.
- Textes (titres, descriptions) en anglais.

## Références
- https://developer.apple.com/documentation/appintents/siri-ai-developer-preview.md
- https://developer.apple.com/documentation/appintents/bringing-custom-actions-and-content-to-siri.md
- https://developer.apple.com/documentation/appintents/orchestrating-complex-actions-with-app-skills.md
