# Google Play listing

## English (en-US)

- App name: New Words: Vocabulary Builder
- Short description: Save the words you meet, then read them again in stories made from them

### Full description

Met a word you don't know? Save it. You never pay to see it again.

It's explained in your own language, with examples.
Then it turns up in a short story written from your words.
Hear it, type it, say it back.
It returns just as you're about to forget.

500 words free, no time limit. Premium (monthly or yearly, renews until you cancel) only removes the limit. Your words stay either way.
AI writes the explanations and stories and can be wrong; tap Report if so. Other learners can read your stories in Discover, without your name. Needs an account and internet.
Privacy: https://newwords.shukebeta.com/privacy-policy
Terms: https://shukelabs.com/newwords/terms/

## 简体中文 (zh-CN)

- App name: New Words 生词本：用故事记单词
- Short description: 碰见生词就存下，再到用它写成的小故事里重逢

### Full description

碰见生词，存下来。存过的词，看它永远不收钱。

用你的母语讲明白，配上例句。
再拿你的生词，写成一篇小故事给你读。
听一听，写一写，说一说。
快忘的时候，它会回来。

前 500 个词免费，不限时间。高级版（按月或按年，自动续费，可随时取消）只是去掉这个上限。订不订，你的词都在。
释义和故事由 AI 写成，难免有错，见错请点“举报”。你的故事会出现在“发现”里给别的学习者看，不带你的名字。需要账号和网络。
隐私政策：https://newwords.shukebeta.com/privacy-policy
使用条款：https://shukelabs.com/newwords/terms/

## Both languages

- Support URL: https://newwords.shukebeta.com
- Privacy Policy URL: https://newwords.shukebeta.com/privacy-policy

## Operator notes (not store copy)

This draft is for the future Play listing. The Android app sells the subscriptions `premium_monthly` and `premium_yearly` through Google Play Billing. Create both in Play Console, each with one auto-renewing base plan. The app sends the Play purchase token to the backend (`/Entitlement/VerifyGoogle`) and acknowledges the purchase only after the backend accepts it; Google Play refunds a purchase that stays unacknowledged for three days. The backend needs its Google Play settings before the first sale, otherwise it refuses every purchase.
