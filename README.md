# GymGuide

A gym exercise tutorial and learning app built with Flutter. It is a tutorial
library only: no workout planner, diet or tracking, and no login.

## Features

| Requirement | Where |
|---|---|
| Browse all exercises | Home → "All Exercises" list / card |
| Browse by muscle group (chest, back, shoulders, biceps, triceps, legs, abs) | Home → muscle group grid → `ExerciseListScreen` |
| Search by name | Home search bar → `SearchScreen` |
| Filter by muscle group, equipment, difficulty | `SearchScreen` filter chips (difficulty also on group lists) |
| Target muscles, equipment, difficulty | Detail → info card |
| Tutorial video | Detail → in-app YouTube player, with "Watch on YouTube" fallback |
| Step-by-step guide: starting position, movement, breathing, form tips | Detail sections |
| Common mistakes and safety tips | Detail sections |
| Related / similar exercises | Detail → "Related Exercises" strip |

## Data (no backend)

All content lives in [`assets/data/exercises.json`](assets/data/exercises.json):
35 exercises, 5 per muscle group. To add or edit an exercise, edit that file.
Each entry has the following fields:

```
id, name, muscleGroup (chest|back|shoulders|biceps|triceps|legs|abs), summary,
targetMuscles[], secondaryMuscles[], equipment[], difficulty (Beginner|Intermediate|Advanced),
videoId (YouTube id), startingPosition, steps[], breathing, formTips[],
commonMistakes[], safetyTips[], relatedIds[]
```

`ExerciseRepository` (`lib/data/exercise_repository.dart`) loads the file
once and answers every query in memory. To move to Firebase later, change only
`load()` to read the same shape from Firestore.

Videos are embedded YouTube tutorials (by ID). They need internet. If a video
is removed or blocks embedding, the app shows a "Watch on YouTube" fallback.

## Project structure

```
lib/
  main.dart                     app + splash
  theme.dart                    dark theme and colours
  models/exercise.dart          Exercise, MuscleGroup, Difficulty
  data/exercise_repository.dart load, search, filter, related
  screens/                      home, exercise list, search, exercise detail
  widgets/                      cards, tags, video player
```

## Run

```
flutter pub get
flutter run
flutter test
```
