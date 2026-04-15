# KidTech – Study App

A Flutter-based kids learning app backed by Supabase.

---

## Supabase Content Management Guide

This guide explains how to upload step images and lesson videos directly from the **Supabase Dashboard** — no code required.

---

### Database Schema (quick reference)

| Table | Key columns |
| --- | --- |
| `lessons` | `id`, `title`, `grade_id`, `image_url`, `video_url` |
| `lesson_stages` | `id`, `lesson_id`, `stage_order`, `description`, `image_url` |

- `lessons.image_url` — cover image shown on the lesson card
- `lessons.video_url` — intro/tutorial video for the lesson
- `lesson_stages.image_url` — step-by-step image shown inside the lesson detail screen

---

## Part 1 — Upload Step Images

Each lesson has multiple steps stored in the `lesson_stages` table. Every step has an `image_url` column that points to a file in Supabase Storage.

### Step 1 — Upload the image file to Storage

1. Go to your Supabase project → **Storage** (left sidebar).
2. Open the bucket that holds lesson content (e.g. `lesson-images` or `content`). If the bucket does not exist yet, click **New bucket**, give it a name like `lesson-images`, and set it to **Public**.
3. Inside the bucket you can create a folder to stay organised. Recommended structure:

   ```text
   lesson-images/
     archa-yasash/
       step-1.jpg
       step-2.jpg
       step-3.jpg
     qushcha/
       step-1.jpg
       ...
   ```

4. Click **Upload file**, select the image from your computer, and confirm.
5. After the upload finishes, click the file name in the list. On the right panel you will see **Get URL** or a copy icon next to the file path.
6. Click **Copy URL**. The URL will look like:

   ```text
   https://xxxxxxxxxxxx.supabase.co/storage/v1/object/public/lesson-images/archa-yasash/step-1.jpg
   ```

   Copy this full URL — you will paste it into the database in the next step.

### Step 2 — Update the `lesson_stages` row with the URL

1. Go to **Table Editor** (left sidebar) → select the `lesson_stages` table.
2. Find the row you want to update. Use the search/filter icon to filter by `lesson_id` if the table is large. The `stage_order` column tells you which step number it is (1 = first step, 2 = second step, etc.).
3. Click anywhere on that row to open the edit panel, or click the pencil icon.
4. Find the `image_url` column and paste the URL you copied in Step 1.
5. Click **Save** (or press Enter).
6. Repeat for every step of the lesson.

---

## Part 2 — Upload Lesson Videos

Each lesson can have one video stored in `lessons.video_url`.

### Step 1 — Upload the video file to Storage

1. Go to **Storage** → open (or create) a bucket for videos, e.g. `lesson-videos`. Set it to **Public**.
2. Recommended folder structure inside the bucket:

   ```text
   lesson-videos/
     archa-yasash.mp4
     qushcha.mp4
     tipratikan.mp4
   ```

3. Click **Upload file**, select the `.mp4` file, and confirm. Video files can be large — wait for the upload to complete fully before copying the URL.
4. Click the file name → **Copy URL**. It will look like:

   ```text
   https://xxxxxxxxxxxx.supabase.co/storage/v1/object/public/lesson-videos/archa-yasash.mp4
   ```

### Step 2 — Update the `lessons` row with the video URL

1. Go to **Table Editor** → select the `lessons` table.
2. Find the lesson row by its `title` or `id`.
3. Click the row to edit it.
4. Paste the copied URL into the `video_url` column.
5. Click **Save**.

---

## Part 3 — Update Lesson Cover Images

The cover image (shown on the lesson card in the home screen) is stored in `lessons.image_url`.

### Steps

1. Go to **Storage** → upload the cover image to a bucket (e.g. `lesson-images/covers/archa-yasash.jpg`).
2. Copy the public URL.
3. Go to **Table Editor** → `lessons` table.
4. Find the lesson row, click to edit, paste the URL into the `image_url` column, and save.

---

## Part 4 — Checking Your Work

After saving, you can verify everything looks right without running the app:

1. In **Table Editor**, click the row you just updated and confirm the URL is present.
2. Paste the URL directly into a browser — the image or video should open/play. If you get a 404, the file path in Storage does not match the URL you pasted.
3. Make sure the bucket is **Public**. If the bucket is private the app will get a 403 error. To check: **Storage** → click the bucket name → **Bucket settings** → confirm "Public bucket" is toggled on.

---

## Common Mistakes

| Problem | Fix |
| --- | --- |
| Image/video not showing in app | Check the bucket is set to **Public** |
| URL copied but image is broken | Re-copy the URL from Storage — make sure it starts with `https://` and ends with the file name |
| Wrong step showing the wrong image | Double-check `stage_order` in `lesson_stages` — order starts from 1 |
| Steps appearing in wrong order | The `stage_order` column controls order. Make sure values are `1, 2, 3...` for each lesson |
| Video not playing | Make sure the file is `.mp4` format. Large files may need a moment to buffer |

---

## Summary — Quick Cheat Sheet

```text
Upload step image:
  Storage → lesson-images bucket → upload file → copy URL
  → Table Editor → lesson_stages → find row by lesson_id + stage_order → paste URL → save

Upload lesson video:
  Storage → lesson-videos bucket → upload file → copy URL
  → Table Editor → lessons → find row by title → paste URL into video_url → save

Upload lesson cover:
  Storage → lesson-images/covers → upload file → copy URL
  → Table Editor → lessons → find row by title → paste URL into image_url → save
```

---

## Part 5 — Add Quiz Questions for a Lesson

Quiz questions live in the `quiz_questions` Supabase table. The app reads them live — add a row and it appears immediately on the next app launch.

### First-time setup — create the table

Run this once in **SQL Editor** (left sidebar → SQL Editor → New query):

```sql
CREATE TABLE quiz_questions (
  id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lesson_title  TEXT    NOT NULL,
  question      TEXT    NOT NULL,
  type          TEXT    NOT NULL CHECK (type IN ('singleChoice', 'multipleChoice')),
  options       JSONB   NOT NULL,
  answer        JSONB   NOT NULL
);
```

Click **Run**.

### Column reference

| Column | Type | What to put |
| --- | --- | --- |
| `lesson_title` | text | Exact lesson name, e.g. `Archa yasash` |
| `question` | text | The question text |
| `type` | text | `singleChoice` or `multipleChoice` |
| `options` | jsonb | JSON array of answer strings |
| `answer` | jsonb | For single: the index number (0-based). For multiple: array of index numbers |

### How to add a question

1. Go to **Table Editor** → `quiz_questions`.
2. Click **Insert row** (top right).
3. Fill in the columns:

**Single-choice example** (one correct answer):

```text
lesson_title  →  Archa yasash
question      →  Archa yasash uchun qanday material kerak?
type          →  singleChoice
options       →  ["Qog'oz", "Plastilin", "Mato", "Yog'och"]
answer        →  1
```

`answer: 1` means the second option (`Plastilin`) is correct (counting from 0).

**Multiple-choice example** (several correct answers):

```text
lesson_title  →  Archa yasash
question      →  Qaysi ranglar ishlatiladi?
type          →  multipleChoice
options       →  ["Yashil", "Qizil", "Ko'k", "Sariq"]
answer        →  [0, 1]
```

`answer: [0, 1]` means both `Yashil` and `Qizil` are correct.

1. Click **Save**.
2. Add as many questions as you want for that lesson. The app shows all of them.

---

## Part 6 — Add Exercises for a Lesson

Exercises live in the `exercises` Supabase table. Two types exist: **ordering** (drag items into the right sequence) and **matching** (connect left items to right items).

### First-time setup — create the exercises table

Run this in **SQL Editor**:

```sql
CREATE TABLE exercises (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  lesson_title TEXT   NOT NULL,
  type         TEXT   NOT NULL CHECK (type IN ('ordering', 'matching')),
  title        TEXT   NOT NULL,
  data         JSONB  NOT NULL
);
```

Click **Run**.

### Exercise column reference

| Column | Type | What to put |
| --- | --- | --- |
| `lesson_title` | text | Exact lesson name, e.g. `Archa yasash` |
| `type` | text | `ordering` or `matching` |
| `title` | text | Short title shown above the exercise |
| `data` | jsonb | JSON object — format depends on type (see below) |

### How to add an Ordering exercise

The user must drag the items into the **correct order** (left to right, top to bottom). The correct order is the order you write them in the `items` array.

1. Go to **Table Editor** → `exercises` → **Insert row**.
2. Fill in:

```text
lesson_title  →  Archa yasash
type          →  ordering
title         →  Qadamlarni to'g'ri tartibga qo'ying
data          →  {
                   "prompt": "Archa yasash qadamlarini tartibga soling",
                   "items": [
                     "Qog'ozni kesib oling",
                     "Uchburchak shaklini yasang",
                     "Barglarni yopishtiring",
                     "Bezatish uchun rang bering"
                   ]
                 }
```

The `items` array order is the **correct answer**. The app shuffles them for the user.

1. Click **Save**.

### How to add a Matching exercise

The user must connect each left item to its correct right item. The pairing is defined by position — first left pairs with first right, second with second, etc.

1. Go to **Table Editor** → `exercises` → **Insert row**.
2. Fill in:

```text
lesson_title  →  Archa yasash
type          →  matching
title         →  Moslikni toping
data          →  {
                   "prompt": "Har bir narsani uning rangiga ulang",
                   "pairs": [
                     { "left": "Barg", "right": "Yashil" },
                     { "left": "Tana", "right": "Jigarrang" },
                     { "left": "Yulduz", "right": "Sariq" }
                   ]
                 }
```

Each `{ "left": "...", "right": "..." }` is one pair. The app shuffles the right column — the user must match them back.

1. Click **Save**.

---

## Common Mistakes (Quiz & Exercises)

| Problem | Fix |
| --- | --- |
| Quiz not showing for a lesson | Check `lesson_title` matches **exactly** (same spelling, same capitalisation) as the lesson title in the `lessons` table |
| Answer index wrong | Options are **0-based** — first option is `0`, second is `1`, third is `2` |
| Multiple-choice answer not accepted | Wrap all correct indices in an array: `[0, 2]` not just `0, 2` |
| Ordering exercise items in wrong order | The `items` array order IS the correct answer — reorder them in the JSON |
| Matching exercise wrong pairs | Each object in `pairs` is one correct match — `left` always maps to `right` in the same object |
| `options` or `data` column rejected | Make sure it is valid JSON — use double quotes `"` not single quotes `'` inside the JSON |

---

## Updated Quick Cheat Sheet

```text
Add quiz question:
  Table Editor → quiz_questions → Insert row
  → lesson_title (exact), question, type (singleChoice/multipleChoice)
  → options: ["A","B","C","D"]
  → answer: 0   (single)  OR  [0,2]  (multiple)

Add ordering exercise:
  Table Editor → exercises → Insert row
  → lesson_title, type: ordering, title
  → data: {"prompt":"...","items":["step1","step2","step3"]}
  (items order = correct answer)

Add matching exercise:
  Table Editor → exercises → Insert row
  → lesson_title, type: matching, title
  → data: {"prompt":"...","pairs":[{"left":"A","right":"1"},{"left":"B","right":"2"}]}
```
