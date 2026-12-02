# Flutter MVVM Skills

An installable agent skill for building Flutter apps in the style of [MarlonJD/mvvm_starter](https://github.com/MarlonJD/mvvm_starter). It guides an agent from `flutter create` through the first feature, package selection, route ownership and tests. The generated app runs independently of the skill.

## Use in Codex

From a checkout of this repository, link the skill into your user skills directory.

```sh
mkdir -p "$HOME/.agents/skills"
ln -s "$PWD/skills/flutter-mvvm" "$HOME/.agents/skills/flutter-mvvm"
```

For a project-scoped installation, copy the complete `skills/flutter-mvvm` folder into that project's `.agents/skills/` instead. Start a new Codex session and invoke `$flutter-mvvm`. Agents that read the Agent Skills format can use the same folder. [Codex skill discovery](https://learn.chatgpt.com/docs/build-skills)

## Create a project

> Use $flutter-mvvm to create an Android and iOS app called field_notes. Build a visit form and an equipment note. Both unfinished drafts should survive an interruption. Keep the single-use entry code transient.

The agent generates the native hosts with the installed Flutter SDK, wires the first user journey and tests its state lifetimes. An existing Flutter app enters the workflow at the feature step. [Project creation example](skills/flutter-mvvm/references/start-a-project.md)

## What the skill covers

| Decision | Guide |
| --- | --- |
| Wiring the View, ViewModel, repository and data sources | [Feature architecture](skills/flutter-mvvm/references/architecture.md) |
| Choosing and placing direct pub.dev dependencies | [Package map and import checker](skills/flutter-mvvm/references/packages.md) |
| Distinguishing a restorable draft from a request, secret or saved record | [State lifetimes and route setup](skills/flutter-mvvm/references/restoration.md) |
| Checking Back, process recreation and deliberate cold starts | [Verification](skills/flutter-mvvm/references/verification.md) |

## Test this repository

Run `python3 tool/verify.py` from the checkout with Flutter on your PATH. The suite uses an isolated skill install and a newly generated Flutter app. Use `--offline` when both locked dependency sets are already in the pub cache. The automated suite uses Flutter 3.44.8 and Dart 3.12.2. The target project selects its own SDK and compatible packages. [Evaluation scenarios and findings](evals/README.md)

[MIT license](LICENSE)
