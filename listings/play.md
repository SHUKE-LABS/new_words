# Google Play listing

## Store fields

- App name: New Words
- Short description: Save words, review with spaced repetition, and learn through AI stories.
- Support URL: https://newwords.shukebeta.com
- Privacy Policy URL: https://newwords.shukebeta.com/privacy-policy

### Full description

New Words is a vocabulary companion for language learners.

Save words as you encounter them and keep the useful context nearby. Each saved word can include an AI-generated explanation, examples, pronunciation help, and learning-language context.

Remember more with focused review:

- See words that are due for review.
- Revisit your saved vocabulary and learning progress.
- Practise a little each day instead of cramming.

Make vocabulary memorable with stories:

- Generate short stories from your recent words.
- Browse your story library and favourites.
- Read sentence by sentence, listen aloud, or practise speaking.

If an AI-generated story or explanation is offensive or incorrect, tap Report on the content. New Words opens a pre-filled email to `newwords.via.stories@gmail.com`; review the report and tap Send to submit it.

Speaking practice uses your device's speech recognizer and needs microphone permission. Read-aloud uses the device text-to-speech service. The app supports English, Chinese, Spanish, French, German, Japanese, and Korean interface languages.

New Words requires an account and an internet connection for account-backed features. Your vocabulary and generated learning content are associated with your account so you can continue learning across sessions.

New Words is free for up to 500 saved words. Premium removes the limit and is available as a monthly or yearly subscription. Payment is charged to your Google Play account and the subscription renews automatically until you cancel it in Google Play, under Payments & subscriptions > Subscriptions.

### Operator notes (not store copy)

This draft is for the future Play listing. The Android app sells the subscriptions `premium_monthly` and `premium_yearly` through Google Play Billing. Create both in Play Console, each with one auto-renewing base plan. The app sends the Play purchase token to the backend (`/Entitlement/VerifyGoogle`) and acknowledges the purchase only after the backend accepts it; Google Play refunds a purchase that stays unacknowledged for three days. The backend needs its Google Play settings before the first sale, otherwise it refuses every purchase.
