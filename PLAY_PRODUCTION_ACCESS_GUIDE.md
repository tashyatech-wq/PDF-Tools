# Production Access: Compliance Tracker and Application Prep

Source: https://support.google.com/googleplay/android-developer/answer/14151465
(personal developer accounts created after 13 Nov 2023). Last updated: 2026-11-30.

Items marked **[Console]** can only be done or confirmed in Play Console.

## 0. Rejection history

- **2026-11-25:** rejected, 4 of 14 continuous days.
- **2026-12-06 (second rejection):** "More testing required". Possible reasons
  Google gave: testers were not engaged with the app, and best practices were
  not followed (gather user feedback and act on it through app updates).
  Google's instruction: **test with closed testing for an additional 14 days
  with real testers** before applying again.
  - Restart the 14-day plan from the day engagement actually begins. Earliest
    reapply: **start date + 14 days** (if started 2026-12-07, then 2026-12-21).
  - Passing the tester count is not enough. Google judges engagement and
    whether you shipped updates in response to feedback.
  - Plan: (1) recruit real testers and keep 15-20 opted in; (2) get each to use
    every feature on several different days; (3) collect feedback in the log
    below; (4) ship at least one update (versionCode 4+) that fixes or improves
    something testers reported, and note it in the log; (5) only then reapply
    with specific, true answers in Parts 1 and 3.

### Plan from 2026-12-10 (version 1.0.7, versionCode 10)

- Build to upload to the closed track: 1.0.7+10 (`app-release.aab`).
- Testers: a paid tester service (Testers Community) is being used. Its setup
  step says to add the Google Group `testers-community@googlegroups.com` under
  Closed testing -> Testers -> **Google Groups** (not Email lists), select all
  countries, send changes for review and publish.
- The service only counts if testers really use the app. Ask them to try every
  tool on different days and send feedback; log it in the table in section 2.
  Do not pay for reviews or ratings.
- Earliest reapply: 14 full days after the testers are opted in and active
  (about 2026-12-24 if they start on 2026-12-10), then a review of about a week.
- Keep ads off for launch: all four `show_*` Remote Config flags `false`
  until AdMob approves the new account; then set `use_test_ads` to `false`.

## 1. Core requirement: 12 testers, 14 continuous days

- [ ] **[Console]** Record the date the 12th tester opted in: `____`.
  The 14-day clock starts there. Estimate: 4 days at the 2026-11-25 review
  means about 2026-11-21, so earliest reapply about **2026-12-05**.
- [ ] **[Console]** Add 3-8 spare testers (aim for 15-20) so one opt-out
  doesn't drop the count below 12. A tester who opts out and back in only
  counts if their 14 days are consecutive.
- [ ] **[Console]** Daily until reapply: Closed testing -> Testers tab, confirm
  the opted-in count is still 12 or more. Log it below.
- [ ] Message every tester: "Stay opted in for at least 14 days. Please don't
  leave the test or uninstall the app."
- [ ] **[Console]** On reapply day, confirm 12 or more testers are still
  opted in AND 14 consecutive days have passed.

| Date | Opted-in count | Notes (drops, new testers) |
|---|---|---|
| | | |

## 2. Tester engagement (Google can require more testing if this is weak)

Send this to testers (WhatsApp/Telegram group recommended):

> Thanks for testing PDF Tools. Please keep the test joined for 14 days.
> Over that time please try, at least once each: Merge, Split, Compress,
> Unlock (password), Scan to PDF (camera), Save a PDF, open the Saved tab,
> share/export a result. Also open the app on a few different days.
> Report anything that crashes, freezes, looks wrong, or confuses you.
> Reply in this group or use the "Send feedback" option on the Play test page.
> Tell us your phone model and Android version if you hit a problem.

- [ ] Create the tester messaging group and post the message above.
- [ ] Ask testers for a mix of devices/Android versions.
- [ ] **[Console]** Review Monitor and improve -> Ratings and reviews ->
  Testing feedback weekly.
- [ ] Reply to testers and fix reported bugs; push a fixed build to the
  closed track (bump versionCode each time).
- [ ] **[Console]** Run the **pre-launch report** on the closed-track build and fix
  crashes it finds.

### Feedback log (needed for the application, Part 1 and Part 3)

| Date | Tester/source | Feedback | Action taken | Fixed in versionCode |
|---|---|---|---|---|
| | | | | |

## 3. Application answers (draft, fill brackets with real facts)

Answers only on facts: don't claim feedback or fixes that didn't happen.

**Part 1: About your closed test**
- Recruiting ease: [choose the honest option in the form]
- Engagement: [How many testers used each feature; what differed from
  expected real-user behavior.]
- Feedback summary and collection method: [e.g. messaging group plus Play
  testing feedback; summarize themes from the log above.]

**Part 2: About your app**
- Target audience: Adults 18+ who need to handle PDFs on their phone:
  students, office workers, freelancers, small-business owners.
- Value proposition: Merge, split, compress, unlock and scan to PDF directly
  on the device. Works offline, no sign-up, no subscription; files are
  processed locally and aren't uploaded.
- First-year installs: [pick a realistic range].

**Part 3: Production readiness**
- Changes from testing: [from the feedback log.]
- Readiness: Tested on [N] devices / Android versions by [N] testers over 14+
  days; pre-launch report reviewed with [result]; crashes and reported bugs
  fixed; policy declarations (data safety, ads, content rating, target
  audience) completed and match the listing.

## 4. Policy checks before applying

Verified in the repo/docs:
- [x] No login/account, so no test credentials needed.
- [x] Monetization (ads, no IAP) matches the draft listing.
- [x] Privacy policy URL live; in-app link present (1.0.1).
- [x] Release/scanner crash fixes in history.

Must be confirmed in Play Console:
- [ ] **[Console]** App content: every declaration shows Complete (privacy policy,
  ads = Yes, app access, content rating, target audience = 18+ / not for
  children, data safety, ads SDK, etc.). Answers: see PLAY_STORE_LISTING.md.
- [ ] **[Console]** Store listing (name, descriptions, screenshots, icon, feature
  graphic) uploaded and matching the 18+ audience and ads declaration.
- [ ] **[Console]** Latest build (versionCode 3 or newer) is on the closed track.
- [ ] **[Console]** Pre-launch report shows no crashes.
- [ ] **[Console]** Developer account details (legal name/address, contact info,
  payment profile) accurate.
- [ ] Review the Developer Content Policies once more (ads, permissions,
  misleading claims such as "no subscription" must be true).

## 5. Standing playbook (apply to EVERY app, every closed test and production application)

Source: https://www.testerscommunity.com/blog/google-play-production-access-rejected (third-party vendor blog, updated Sep 2026; not official Google policy, but the user has marked it as the tried-and-tested method to follow strictly).

Why Google rejects ("more testing required"): form answers weak/vague; app never updated during the test (looks like feedback ignored); testers judged not to have really used the app (can happen even with 14 days of daily use).

Three-step fix:
1. **Releases during the 14-day closed test:** publish at least 3 new closed-testing releases, minor changes are fine, each with release notes describing what improved. Do this even if no issues were reported.
2. **App quality:** professional UI/UX, no bugs or overflowing layouts. Check Play Console > Pre-launch report, fix what it lists, upload a new release. Keep total issues under 10.
3. **Production access form (10 questions):** every answer at least 250-300 characters, specific and real.

Form answer guidance:
- Q1 Recruiting: how testers were found (friends/family, paid testing provider, online communities matching the target audience).
- Q2 Ease of recruiting: short, honest.
- Q3 Engagement: how testers used the app, bugs found, improvements suggested.
- Q4 Feedback summary and how it was collected (direct conversations, Play Store feedback, screenshots, reviews, email).
- Q5 Changes made because of the test: concrete (UI changes, new features, fixes), never just "minor bug fixes".
- Q6 Why the app is ready for production: refined UI, stable, feedback addressed.
- Q7 What was done differently this time: feedback built into the dev cycle, accessibility, usability.
- Q8-Q10: app specific.
- State how many builds were uploaded and what changed in each.

Per-app checklist: [ ] 12+ testers opted in, 14 continuous days  [ ] 3+ new closed releases with real release notes  [ ] Pre-launch report reviewed, issues < 10  [ ] feedback log kept  [ ] every form answer 250+ chars with real specifics.
