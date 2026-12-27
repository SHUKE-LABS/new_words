# Privacy and Play Data safety

- Privacy policy: <https://shukelabs.com/newwords/privacy/>
- Account deletion: <https://shukelabs.com/delete-account/>

## Data safety summary

Source-backed answers for the Play Data safety form and Apple's App Privacy form.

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
| Advertising, analytics, and tracking | No configured collection | — | — | `pubspec.yaml`, no analytics endpoint in `lib/common/constants/api_constants.dart` |

## Retention and deletion note

AI-written stories and explanations stay after account deletion, unlinked from the person. This repository does not specify a server retention period. Confirm backend deletion and any legal retention obligations before submitting store forms.
