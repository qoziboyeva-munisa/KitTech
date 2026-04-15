# Content Upload Folder

Drop your lesson videos and step images here, then run the upload script.

## Folder Structure

```
content/
  grade1/
    lesson_crane/
      video.mp4          ← lesson intro/full video
      steps/
        step1.jpg
        step2.jpg
        step3.jpg
        ...
    lesson_boat/
      video.mp4
      steps/
        step1.jpg
        ...
  grade2/
    lesson_frog/
      ...
  grade3/
    lesson_butterfly/
      ...
  grade4/
    lesson_dragon/
      ...
  materials/
    paper/
      image.jpg
    scissors/
      image.jpg
    glue/
      image.jpg
```

## Rules
- Lesson folder name becomes the lesson title (underscores → spaces, capitalised).
- Video must be named `video.mp4`.
- Step images must be named `step1.jpg`, `step2.jpg`, etc. in order.
- Material image must be named `image.jpg`.

## Upload
```bash
dart run scripts/upload_to_supabase.dart
```
