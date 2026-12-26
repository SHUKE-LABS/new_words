# App Privacy and Play Data safety draft

This is a source-backed draft for the current client. It describes what the app sends to its backend, what it stores on the device, and what platform services process on its behalf. Server retention periods are not defined in this repository and are intentionally not guessed here.

## Store answers

### Account and authentication

The app collects an email address to create and authenticate an account. A password is entered for registration or sign-in and sent to the account API; the client stores an access token and the account email locally for the active session. Account language choices are sent with registration/account updates.

Google sign-in (Android, iOS, web) and Apple sign-in (iOS) are optional. The client sends the provider's ID token to the account API, and for Apple also an authorization code. From the token the API takes the provider's account identifier, the email address (for Apple, possibly a private relay address) and whether it is verified, and uses them to create or link the account. For Apple, the API also stores a refresh token, which it uses to revoke the app's access when the account is deleted.

Evidence: `lib/apis/account_api_v2.dart` (`/auth/login`, `/auth/register`, `/account/myInformation`, `ApiConstants.authGoogleLogin`, `ApiConstants.authAppleLogin`), `lib/services/google_auth_service.dart`, `lib/services/apple_auth_service.dart`, `lib/services/account_service_v2.dart`, `lib/entities/user.dart`, and `lib/common/constants/storage_keys.dart`. In `NewWords.Api`: `src/NewWords.Api/Entities/UserExternalLogin.cs` and, under `src/NewWords.Api/Services/`, `GoogleAuthService.cs`, `AppleAuthService.cs`, `ExternalLoginAuthService.cs`, and `AppleExternalLoginTokenRevocationHook.cs`.

### Vocabulary, explanations, stories, and progress

The app collects the words a learner saves, their generated explanations and examples, story content, story favourites/read state, and learning-progress data needed to provide vocabulary review and story features. These are account-backed learning content, not advertising data.

Evidence: `lib/common/constants/api_constants.dart` (`/vocabulary/*`, `/stories/*`), `lib/apis/vocabulary_api_v2.dart`, `lib/apis/stories_api_v2.dart`, `lib/services/vocabulary_service_v2.dart`, `lib/services/stories_service_v2.dart`, and `lib/entities/word_explanation.dart` / `lib/entities/story.dart`.

### AI-content reports

The Report action is available beside AI-generated story and explanation text. When a learner chooses a reason (offensive, wrong or other) and optionally adds a note, the client opens a pre-filled email to `newwords.via.stories@gmail.com` containing the content type, content ID, full generated text, reason, and note. The learner reviews the message and chooses whether to send it; the client does not upload a report automatically or confirm final email delivery.

Evidence: `lib/features/reporting/presentation/report_content_dialog.dart`, `lib/services/content_report_service.dart`, and the Report controls in the story, vocabulary, and memories presentation widgets.

### Speech and microphone use

Speaking practice requests microphone and speech-recognition permission. The app passes speech to the platform recognizer and uses the resulting text to score the exercise on the device. The text stays in memory: the app does not store, log, or upload it. This client has no API endpoint that uploads raw microphone audio. Platform speech services may process audio under their own policies.

Evidence: `lib/services/stt_service.dart`, `lib/services/mic_permission_service.dart`, `lib/features/practice/presentation/speaking_view.dart`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`, and the speech note in `README.md`.

### Local device storage

The client stores authentication/session values and user preferences locally, including the access token, email, language choices, locale, theme, playback rate, and text-to-speech voice selection. These values are device storage, not a separate analytics collection.

Evidence: `lib/common/constants/storage_keys.dart`, `lib/providers/auth_provider.dart`, `lib/providers/locale_provider.dart`, `lib/services/account_service_v2.dart`, `lib/services/tts_voice_prefs.dart`, and `lib/features/stories/data/story_playback_prefs.dart`.

### Account deletion

An authenticated user can permanently request account deletion from the in-app account-deletion flow. The request uses the account deletion endpoint; the app also exposes the deletion route for the public web/deep-link flow. The account, word list, progress, favorites and settings are deleted. AI-written stories and explanations stay, with nothing that links them to the person.

Public deletion page: <https://shukelabs.com/delete-account/>

Evidence: `lib/features/settings/presentation/delete_account_screen.dart`, `lib/common/constants/routes.dart` (`/account/delete`), and `lib/apis/account_api_v2.dart` (`/account/delete`).

### Purchases and entitlement verification

On Apple platforms, the app uses the platform in-app purchase service for subscription transactions and sends the Apple transaction ID to the backend for entitlement verification before granting premium access. On Android, the app uses Google Play Billing and sends the Play purchase token to the backend, which checks it with the Google Play Developer API before granting premium access. Apple and Google process the payment; the app does not receive card details.

Evidence: `lib/services/subscription_service.dart`, `lib/services/entitlement_service.dart`, `lib/apis/entitlement_api.dart` (`/Entitlement/Status`, `/Entitlement/VerifyApple`, `/Entitlement/VerifyGoogle`), `pubspec.yaml` (`in_app_purchase`), and `README.md`.

### Analytics, advertising, and tracking

No analytics, advertising, or cross-app tracking SDK is configured in this client. The privacy-policy screen explicitly states that the app does not use analytics, advertising, or tracking services that collect personal information. The `logger` dependency is used for local application diagnostics; no remote analytics endpoint is defined.

Evidence: `pubspec.yaml`, `lib/features/legal/presentation/privacy_policy_screen.dart`, `lib/utils/app_logger.dart`, and the absence of analytics endpoints in `lib/common/constants/api_constants.dart`.

## Data safety classification summary

| Data category | Collected or processed | Linked to account | Purpose | Evidence |
| --- | --- | --- | --- | --- |
| Email and account credentials | Yes; email is account data, password is submitted for authentication | Yes | Account creation and sign-in | `lib/apis/account_api_v2.dart`, `/auth/login`, `/auth/register` |
| User IDs: provider account identifier | Yes, if the person signs in with Google or Apple | Yes | Account creation, linking, and sign-in | `lib/services/google_auth_service.dart`, `lib/services/apple_auth_service.dart`, `NewWords.Api` `UserExternalLogin.ProviderSubject` |
| User-generated vocabulary and stories | Yes | Yes | Core learning features, review, and story generation | `lib/apis/vocabulary_api_v2.dart`, `lib/apis/stories_api_v2.dart` |
| AI-content reports | Optional; only if the learner sends the pre-filled email | Not by this client endpoint | Report offensive or incorrect generated content | `lib/services/content_report_service.dart`, `lib/features/reporting/presentation/report_content_dialog.dart` |
| Learning activity | Yes; review/read/favourite state | Yes | Learning progress and personalisation | `lib/common/constants/api_constants.dart`, `lib/providers/memories_provider.dart`, `lib/providers/stories_provider.dart` |
| Audio/speech input | Platform speech-recognition processing during speaking practice | Not uploaded by this client as raw audio | Score spoken practice | `lib/services/stt_service.dart`, `README.md` |
| Purchases | Apple transaction identifier or Google Play purchase token, for verification | Yes | Entitlement and subscription handling | `lib/apis/entitlement_api.dart`, `/Entitlement/VerifyApple`, `/Entitlement/VerifyGoogle` |
| App preferences and session token | Stored locally on the device | Local session only | Keep the app signed in and remember preferences | `lib/common/constants/storage_keys.dart`, `lib/providers/auth_provider.dart` |
| Advertising, analytics, and tracking | No configured collection | — | — | `lib/features/legal/presentation/privacy_policy_screen.dart`, `pubspec.yaml` |

## Retention and deletion note

The deletion screen and both privacy policies state that AI-written stories and explanations stay after account deletion, unlinked from the person. The repository does not specify a server retention period. The operator should confirm backend deletion and any legal retention obligations before submitting store forms; this draft does not promise an unsupported deletion timeline.
