## What changed

<!-- One or two sentences. The imperative mood, like a commit subject. -->

## Why

<!-- The problem this solves. Link the issue if there is one. -->

## How it was checked

- [ ] `bash scripts/logic-checks.sh` passes
- [ ] The app builds and the change was tried in a simulator
- [ ] A rule change comes with an assertion in `Tools/LogicChecks/main.swift`

<!-- Say plainly what was not run, if anything. -->

## Things to watch

- [ ] No new dependency
- [ ] Food logged only through `MealLogger.save`
- [ ] "Not medical advice" line still shown wherever a target or estimate appears
- [ ] `Theme` colours and the shared card and button styles used rather than new hardcoded ones
- [ ] `project.pbxproj` not edited by hand
- [ ] No Health data, personal data or keys in the diff
