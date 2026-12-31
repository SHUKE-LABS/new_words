# Changelog

_Generated from release tags with `bash bin/generate-changelog`._

## v1.50.2 … v1.50.1 (2026-12-31)

### Fixes
- fix: speak at the shown speed on Android (#319)
- fix: speak at the shown speed on Apple devices (#320)

### Other Changes
- release: v1.50.1
- release: v1.50.2

## v1.50.0 … v1.49.0 (2026-12-30)

### Features
- feat(subscription): say Switch plan on the other plan's button (#315) (#316)
- feat: point an arrow at + on the empty word list (#317) (#318)

### Other Changes
- release: v1.49.0
- release: v1.50.0

## v1.48.0 (2026-12-29)

### Features
- feat: lead web visitors to the phone app (#313) (#314)

### Other Changes
- release: v1.48.0

## v1.47.0 … v1.45.2 (2026-12-27)

### Features
- feat(settings): set a password on an account that has none (#308) (#310)
- feat(legal): use the one privacy policy on shukelabs.com (#311) (#312)

### Other Changes
- chore(listings): show the current word list cards in the store screenshots (#307) (#309)
- release: v1.45.2
- release: v1.46.0
- release: v1.47.0

## v1.45.1 … v1.43.0 (2026-12-26)

### Features
- feat(subscription): sell Premium on Android through Google Play (#297)
- feat: preferred heart in the word page header, swipe between explanations (#301) (#303)
- feat: captioned store screenshots in two languages and the new listing text (#302) (#304)

### Fixes
- fix(auth): stop requesting the user's name from Apple (#296) (#298)
- fix: preview the first meaning on word list cards (#305) (#306)

### Docs
- docs: disclose Discover story visibility in the privacy policy (#299) (#300)

### Other Changes
- release: v1.43.0
- release: v1.43.1
- release: v1.43.2
- release: v1.44.0
- release: v1.45.0
- release: v1.45.1

## v1.42.1 … v1.40.1 (2026-12-25)

### Features
- feat: show request errors in the app language (#280) (#285)
- feat(settings): add "Sign out on all devices" (#291) (#292)

### Fixes
- fix(vocabulary): accept any word that contains a letter (#282)
- fix(auth): accept every email and password the server accepts (#278) (#283)
- fix(stories): load each tab when it becomes current (#279) (#284)
- fix(stories): split custom words at every comma and line break, and name the limit of 30 (#281) (#286)
- fix(auth): load user settings in the background at start and sign-in (#288) (#289)
- fix(auth): renew the session in the background before it expires (#287) (#290)

### Docs
- docs: disclose Google and Apple sign-in data in the privacy policy (#294) (#295)

### Other Changes
- release: v1.40.1
- release: v1.40.2
- release: v1.40.3
- release: v1.41.0
- release: v1.41.1
- release: v1.41.2
- release: v1.41.3
- release: v1.42.0
- release: v1.42.1

## v1.40.0 … v1.35.0 (2026-12-24)

### Features
- feat: simplify account deletion confirmation (#228)
- feat(subscription): show premium billing period (#229)
- feat(settings): show signed-in account email (#234)
- feat: review due words with Again / Got it grading (#243) (#252)
- feat(release): make per-merge APKs prereleases and promote store builds (#268)
- feat(auth): request a password reset mail from the login page (#274) (#276)

### Fixes
- fix(subscription): handle results during entitlement refresh (#227) (#230)
- fix(stories): reload data after learning language changes (#236)
- fix: reload subscription plans on the paywall (#244)
- fix: stop lists skipping or repeating items when scrolling after a change (#248)
- fix: delete a word after its preferred explanation changed (#249)
- fix: disable New explanation when no model is left (#246) (#250)
- fix: show only the message when a request fails (#247) (#251)
- fix: keep the user signed in when the app opens offline (#253) (#258)
- fix: send the user's timezone when adding a word (#254) (#259)
- fix: reload stale reviews and memories on resume (#255) (#260)
- fix: follow the device timezone for reviews and Memories (#256) (#262)
- fix: show Memories dates in the app language (#257) (#263)
- fix(auth): return to the root route after sign-in and sign-up (#269) (#272)
- fix(speech): resolve every offered learning language to its own locale (#270) (#273)
- fix(stories): handle text of every offered learning language (#271) (#275)

### Docs
- docs: disclose AI privacy providers (#238)
- docs: say stories and explanations stay after account deletion (#242)
- docs: disclose microphone and speech recognition in the privacy policy (#267)

### Other Changes
- release: v1.35.0
- release: v1.36.0
- release: v1.36.1
- release: v1.37.0
- Fix optimistic story read timestamp units (#235)
- release: v1.37.1
- release: v1.37.2
- release: v1.37.3
- release: v1.37.4
- release: v1.37.5
- release: v1.37.6
- release: v1.37.7
- release: v1.37.8
- release: v1.37.9
- release: v1.38.0
- release: v1.38.1
- release: v1.38.2
- release: v1.38.3
- release: v1.38.4
- release: v1.38.5
- ci: refresh the Gradle cache when pubspec.lock changes (#264) (#266)
- release: v1.38.6
- release: v1.38.7
- release: v1.39.0
- release: v1.39.1
- release: v1.39.2
- release: v1.39.3
- release: v1.40.0

## v1.34.2 … v1.31.1 (2026-12-23)

### Features
- feat: configure the Google sign-in client IDs and iOS URL scheme (#219)
- feat: ask for languages after a first Google or Apple sign-in (#220)
- feat: add Sign in with Apple (#221)

### Fixes
- fix(tts): guard mismatched word title speakers (#207)
- fix: show exact listening answer (#216)
- fix: cache word explanations per language pair (#222)
- fix: honor explicit language setup completion (#224)

### Docs
- docs: regenerate dark word detail golden (#217)

### Other Changes
- release: v1.31.1
- Remove redundant listening answer diff labels (#208)
- release: v1.31.2
- feat/issue 209 story appbar add word (#213)
- release: v1.31.3
- fix listening compound spelling equivalence (#214)
- release: v1.31.4
- release: v1.31.5
- release: v1.31.6
- Remove redundant speaking diff legend (#218)
- release: v1.31.7
- release: v1.32.0
- release: v1.33.0
- release: v1.34.0
- release: v1.34.1
- release: v1.34.2

## v1.31.0 … v1.30.0 (2026-12-22)

### Features
- feat: add launcher quick capture (#201) (#202)
- feat(tts): bind inline speech to explicit markdown ranges (#205)

### Fixes
- fix: ship the iOS Add Word shortcut and skip phonetics in inline speech (#203)

### Other Changes
- release: v1.30.0
- release: v1.30.1
- release: v1.31.0

## v1.29.1 … v1.27.0 (2026-12-21)

### Features
- feat: add Google sign-in and email verification (#192)
- feat: speak learning-language prose runs (#196)
- feat: guide missing TTS voices from word detail (#199)

### Fixes
- fix(tts): preserve regional language locales (#197)
- fix(tts): prefer exact-region voice for regional requests (#200)

### Other Changes
- release: v1.27.0
- release: v1.28.0
- release: v1.28.1
- release: v1.29.0
- release: v1.29.1

## v1.26.4 … v1.26.0 (2026-12-20)

### Features
- feat: add dark mode theme preference (#183)

### Fixes
- fix: use palette accent for markdown links (#185)
- fix: align memories dates with configured timezone (#186) (#187)
- fix: preserve markdown link text styles (#190) (#191)

### Other Changes
- release: v1.26.0
- release: v1.26.1
- release: v1.26.2
- test: verify word detail link palette color (#188) (#189)
- release: v1.26.3
- release: v1.26.4

## v1.25.0 … v1.24.8 (2026-12-19)

### Features
- feat: add tap-to-lookup word explanations (#181)

### Fixes
- fix: upgrade Play Billing dependency (#171)
- fix(ci): remove obsolete Play review flag (#173)
- fix: inline word detail TTS runs (#180)

### Other Changes
- release: v1.24.8
- release: v1.24.9
- ci: add mobile release cadence gate (#175)
- release: v1.24.10
- release: v1.24.11
- release: v1.25.0

## v1.24.7 … v1.24.3 (2026-12-18)

### Fixes
- fix(ci): validate iOS release tag with curl; gh is absent on macmini (#165)
- fix(ci): tolerate missing default keychain on the macmini runner (#166)
- fix(ci): archive iOS without xcbeautify on the macmini runner (#167)
- fix: declare iOS export compliance (#169)

### Other Changes
- ci: use action-managed Flutter for iOS (#164)
- release: v1.24.3
- release: v1.24.4
- release: v1.24.5
- release: v1.24.6
- release: v1.24.7

## v1.24.2 … v1.24.1 (2026-12-17)

### Docs
- docs: disclose AI report email payload (#160)

### Other Changes
- release: v1.24.1
- ci: run iOS release on self-hosted macmini (#162)
- release: v1.24.2

## v1.24.0 … v1.23.11 (2026-12-16)

### Features
- feat: add in-app AI content reporting (#158)

### Fixes
- fix(ios): target iOS 15 for Xcode 27 (#156)
- fix: make store listing artifacts launch-ready (#157)

### Other Changes
- ci: add mobile store release pipeline (#151)
- release: v1.23.11
- Add app store listing materials (#152)
- release: v1.23.12
- release: v1.23.13
- release: v1.23.14
- release: v1.24.0

## v1.23.10 (2026-12-07)

### Other Changes
- Fix nested TTS markdown recursion (#147) (#148)
- release: v1.23.10

## v1.23.9 … v1.10.6 (2026-12-06)

### Features
- feat: add NewWords design tokens (#95) (#116)
- feat: add hedgehog state messages (#117)
- feat: redesign new words list (#97) (#119)
- feat: redesign word detail as a card (#98) (#120)
- feat: redesign story detail read view (#121)
- feat(practice): redesign listening and speaking feedback (#122)
- feat(stories): redesign stories surface (#101) (#123)
- feat: redesign navigation and add-word dialog (#125)
- feat: redesign memories and daily words screens (#126)
- feat(settings): redesign settings and account flows (#127)
- feat(subscription): redesign paywall and privacy policy (#107) (#129)
- feat(auth): redesign login and register screens (#130)
- feat: redesign launcher icons across platforms (#131)

### Fixes
- fix: preserve add-word dialog confirm label (#111)
- fix: restore saying hedgehog bubble dimensions (#142)
- fix: size stories appbar tabs correctly (#143)
- fix: make hedgehog color mapper value-equal (#144)
- fix(l10n): correct list refresh labels (#145)

### Refactors
- refactor: remove dead in-app updater (#132)

### Other Changes
- release: v1.10.6
- release: v1.11.0
- release: v1.12.0
- ci(web): build web with Flutter 3.44 like the Android workflows (#118)
- release: v1.12.1
- release: v1.13.0
- release: v1.14.0
- release: v1.15.0
- release: v1.16.0
- release: v1.17.0
- test: cover pending word deletion (#124)
- release: v1.17.1
- release: v1.18.0
- release: v1.19.0
- release: v1.20.0
- release: v1.21.0
- release: v1.22.0
- release: v1.23.0
- release: v1.23.1
- Remove placeholder home route (#133)
- release: v1.23.2
- Localize feature UI surfaces (#134)
- release: v1.23.3
- Fix bold TTS markdown rendering (#141)
- release: v1.23.4
- release: v1.23.5
- release: v1.23.6
- release: v1.23.7
- release: v1.23.8
- test: cover redesign behavior gaps (#146)
- release: v1.23.9

## v1.10.5 (2026-12-04)

### Other Changes
- ci(l10n): enforce complete locale translations (#93)
- release: v1.10.5

## v1.10.4 (2026-12-01)

### Fixes
- fix: keep add-word dialog open on failed submit (#91)

### Other Changes
- release: v1.10.4

## v1.10.3 … v1.10.0 (2026-11-28)

### Features
- feat(subscription): add Apple entitlement paywall (#86)

### Fixes
- fix: clear flutter analyze issues (#87)
- fix: single-flight token refresh (#88)
- fix: bound speaking audio preparation (#78) (#89)

### Other Changes
- release: v1.10.0
- release: v1.10.1
- release: v1.10.2
- release: v1.10.3

## v1.9.1 (2026-08-29)

### Fixes
- fix(stories): stop speaking and scoring the native-language glosses (#84)

### Other Changes
- release: v1.9.1

## v1.9.0 … v1.7.17 (2026-08-28)

### Features
- feat(stories): add slower speech rates and remember the choice (#81)
- feat(tts): select the best installed voice and let the learner choose it (#82)

### Fixes
- fix(ci): cut the release tag on the pubspec bump commit (#77)

### Other Changes
- release: v1.7.16
- release: v1.7.17
- release: v1.8.0
- release: v1.9.0

## v1.7.16 (2026-08-29)

### Other Changes
- release: v1.7.15
- ci: dispatch the Android release build after tagging (#75)

## v1.7.15 … v1.7.0 (2026-08-28)

### Features
- feat(practice): one Read/Listen/Speak switcher over one story (#45)

### Fixes
- fix(subscription): collapse dead IAP branches, await purchase acknowledgement, gate purchasing flag on stream (#48)
- fix(auth): reject requests when token retrieval fails (#52)
- fix(auth): log out and return to login on a 401 (#57)
- fix(auth): stop token refresh from re-entering AuthInterceptor (#62)
- fix(auth): stop getToken from returning a stale token after refresh failure (#64)
- fix(api): wire connectTimeout to Dio Options.connectTimeout (#65)
- fix(vocabulary): bound the add-word retry loop (#69)
- fix(ui): guard setState/context use after async gaps (#70)
- fix(config): fail loudly when API_BASE_URL is unset (#71)

### Refactors
- refactor(constants): collapse duplicate AppConstants, drop dead constants (#54)
- refactor(utils): delete dead timezone utilities (#55)
- refactor(foundation): extract shared InputValidator mixin (#56)
- refactor: share a single JWT decode path in TokenUtils (#73)

### Other Changes
- release: v1.6.0
- release: v1.7.0
- release: v1.7.1
- release: v1.7.2
- release: v1.7.3
- release: v1.7.4
- release: v1.7.5
- release: v1.7.6
- release: v1.7.7
- release: v1.7.8
- release: v1.7.9
- release: v1.7.10
- release: v1.7.11
- release: v1.7.12
- chore: remove duplicate dead DialogService files (#72)
- release: v1.7.13
- release: v1.7.14
- test: add unit tests for InputValidator mixin (#74)

## v1.6.0 … v1.4.0 (2026-08-27)

### Features
- feat(stories): read story aloud sentence by sentence (#39)
- feat(practice): listening mode with dictation and vocab cloze (#43)
- feat(practice): speaking mode — say the sentence back, scored locally (#44)

### Other Changes
- release: v1.3.0
- release: v1.4.0
- release: v1.5.0

## v1.3.0 (2026-08-22)

### Features
- feat(settings): show current version (#33)

### Other Changes
- release: v1.2.1

## v1.2.1 (2026-08-18)

### Fixes
- fix: wait for ready explanation before add navigation (#31)

### Other Changes
- release: v1.2.0

## v1.2.0 (2026-08-02)

### Features
- feat: retry pending explanation adds automatically (#29)

### Other Changes
- release: v1.1.0

## v1.1.0 … v1.0.5 (2026-07-14)

### Features
- feat: surface Pending explanation status with Generate-now recovery (#26)

### Other Changes
- release: v1.0.4
- ci: fast-feedback Android CI (debug smoke + tests), fix runner abort (#25)
- release: v1.0.5

## v1.0.4 … v1.0.1 (2026-07-07)

### Fixes
- fix: gate LogInterceptor request/response body logging behind kDebugMode (#17)
- fix: correct update version check direction (#20)
- fix: replace raw print() in AuthInterceptor with app logger (#21)

### Docs
- docs: sync CHANGELOG and cross-cutting services with shipped code (#10) (#13)

### Other Changes
- Update changelog
- Split Android workflow into CI and Release workflows
- Update changelog
-  Improve translation removal for Latin-based languages
-  Add in-app update functionality from GitHub releases
-  Increase API request timeout limits for better reliability
- Add comprehensive README with architecture, features, and setup guide
- chore: automated versioning and changelog workflow (#12)
- release: v1.0.1
- release: v1.0.2
- release: v1.0.3
- feat/issue 18 redact dio log bodies (#22)

## v0.9.9 (2026-01-10)

### Other Changes
-  Add Android release workflow for automated APK builds

