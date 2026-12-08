# অ্যাকাউন্ট মডেলের mismatch — যাচাই করা তালিকা

**তারিখ:** ২০২৬-১২-০৬
**অভিযোগ:** "system account, user account, agent account এসবের মধ্যে অনেক
mismatch concept বিদ্যমান" — যাচাই করে সত্যি পাওয়া গেছে।

---

## 🔴 ১. `coordinator` scope: সার্ভারে কখনো তৈরি হয় না, ২৬ জায়গায় চেক হয়

```ts
export type Scope = "authority" | "coordinator" | "agent" | "none";
```

কিন্তু `resolveCallerInner()` মাত্র তিনটি মান ফেরত দেয়: `"authority"`,
`"agent"`, `"none"`। **`"coordinator"` কখনো সেট হয় না।**

তবু ২৬টি জায়গায় এই শর্ত আছে:

```ts
if (caller.scope === "authority" || caller.scope === "coordinator") return true;
```

`"coordinator"` শাখাটি **মৃত কোড** — কখনো সত্য হবে না।

### এর ফল

`canDispatch()` = `scope === "authority" && !readOnly`. অর্থাৎ **লিড বণ্টন
কেবল IT/অ্যাডমিন করতে পারে**, কোনো টিম লিডার নয়। অথচ ২৩টি জায়গায়
`requireDispatch()` কল হয় এই বার্তা দিয়ে:

> "Coordinator access required"

**যে ব্যক্তি এই বার্তা পান, তিনি এমন কোনো ভূমিকা খুঁজে পাবেন না যা এটা
পূরণ করে।** এটাই "অযৌক্তিক লজিক ও ভাষা"-র সবচেয়ে স্পষ্ট উদাহরণ।

**✅ ঠিক করা হয়েছে:** বার্তা এখন — _"IT Console (writable) access required to
dispatch leads"_ — যা সত্যি যা লাগে তাই বলে।

---

## 🔴 ২. `deckAccess()` সবসময় `"none"` — কোঅর্ডিনেটর ডেক মৃত

```ts
export function deckAccess(caller: Caller): "full" | "intake" | "none" {
  return "none"; // সবাই জন্য
}
```

`requireDeck()` এর ফলে **সবাইকে** ব্লক করে। `CoordinatorDeckGate` কম্পোনেন্টে
`"full"` / `"intake"` UI আছে, কিন্তু সার্ভার কখনো তা দেয় না।

**✅ তথ্য যোগ করা হয়েছে:** কোডে লেখা আছে কেন ও কী ফল।

---

## 🔴 ৩. `isSellTeamAdmin()` শূন্যবার ব্যবহৃত

```ts
export const SELL_TEAM_ADMIN_IDS = ["WIN2607"];  // Abu Haidar
export function isSellTeamAdmin(caller) { ... }
```

**কোথাও কল হয় না (০ বার)।** অর্থাৎ "Sell Team Admin" ধারণাটি বিদ্যমান
কিন্তু কোনো কাজে লাগছে না — নিয়ম লেখা আছে, প্রয়োগ নেই।

---

## 🔴 ৪. একই মানুষ, তিনটি নাম

| স্তর                       | নাম                                             |
| ------------------------- | ----------------------------------------------- |
| ডেটাবেস (`app_role` enum) | `team_leader`                                   |
| সার্ভার scope              | `coordinator` (মৃত)                              |
| UI লেবেল                  | "Coordinator" **এবং** "Team Leader" (২১ জায়গায়) |

`MyProfileCard.tsx`-এ একই লাইনে:

```tsx
{
  profile.role === "team_leader" ? "Coordinator" : "Sales agent";
}
```

ডেটাবেস বলছে `team_leader`, স্ক্রিন দেখাচ্ছে `Coordinator`।

**প্রভাব:** কেউ জিজ্ঞেস করলে "আমি টিম লিডার না কোঅর্ডিনেটর?" — উত্তরের কোনো
একক সত্য নেই।

**প্রস্তাব (সিদ্ধান্ত আপনার):** ডেটাবেসের শব্দটাই রাখুন — **Team Leader**।
`"coordinator"` scope-টি চিহ্নিত মৃত হিসেবে রেখে দিন, বা পরবর্তী বড়
পরিবর্তনে সরিয়ে দিন।

---

## 🔴 ৫. অতিরিক্ত অযাচিত ভূমিকা

| ধারণা                    | অবস্থা                                                                                                                   |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| `executive_hq`           | `workspace_role_grants` টেবিলে আলাদা — কিন্তু এটি `approval_status` নেই, তাই **অনুমোদন ছাড়াও হার্ডকোডে `approved`** ধরে নেয় |
| PIN authority vs account | একই `scope` ফিল্ডে দুটো আলাদা ধারণা মেশানো                                                                                |
| `readOnly`               | HQ viewing + unapproved account — দুটো ভিন্ন কারণে একই ফ্ল্যাগ                                                              |

### ⚠️ সবচেয়ে ঝুঁকিপূর্ণ

`resolveCallerInner()`-এ:

```ts
if (pinScope === "full" || pinScope === "hq") {
  return { scope: "authority", profile: null, approval: "approved", ... };
}
```

**PIN সেশন `approval: "approved"` হার্ডকোড করে** — যেখানে কোনো প্রোফাইলই নেই।
এর মানে যেকোনো কোড যা `approval === "approved"` দেখে সেটি PIN সেশনেও পাশ
করে। এটা পড়ে ভয়ংকর শোনায়, কিন্তু এটি ডিজাইন অনুযায়ী: PIN সেশন প্রোফাইলহীন
অ্যাডমিন। তবু ভবিষ্যতে কেউ যদি `approval` দিয়ে কাউকে চিনতে চায়, সে ভুল করবে।

**প্রস্তাব:** `approval` শুধু সাইন-ইন করা অ্যাকাউন্টের জন্য রাখুন; PIN সেশনে
`approval: null` দিন এবং আলাদা `via: "pin" | "account"` ফ্ল্যাগ দিন।

---

## ৬. যা ঠিক করার দরকার — অগ্রাধিকার

| #   | কাজ                                     | ঝুঁকি      | ফল                          |
| --- | --------------------------------------- | -------- | --------------------------- |
| ১   | `requireDispatch` বার্তা ঠিক করা         | ✅ হয়েছে  | ব্যবহারকারী সঠিক জায়গায় যাবে |
| ২   | `deckAccess`/`isSellTeamAdmin` মৃত ঘোষণা | ✅ হয়েছে | ভবিষ্যতে কেউ বিভ্রান্ত হবে না  |
| ৩   | এক নামে আসা (Team Leader)               | মাঝারি   | সবাই এক ভাষায় কথা বলবে      |
| ৪   | `approval` থেকে PIN আলাদা করা           | বেশি     | ভবিষ্যতের বাগ প্রতিরোধ        |
| ৫   | `coordinator` scope সরানো               | বেশি     | ২৬ জায়গা বদলাতে হবে         |

---

## ৭. সৎ সীমা

সব দাবি **কোড পড়ে** করা। কোনো লাইভ ডেটাবেস বা সাইন-ইন সেশন এখানে
পরীক্ষা করা যায়নি (§ রিপোর্টের §৫ দেখুন)।
