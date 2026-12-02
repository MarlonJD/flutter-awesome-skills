# Flutter Awesome Skills

The `flutter-awesome-skills` skill builds Flutter apps in the style of MarlonJD's MVVM starter. New apps open their first screen with `go_router` and the Flutter SDK's `WidgetsApp.router`. The product can choose its own design system. The skill covers feature wiring, package selection and restoring interrupted work. [Reference starter](https://github.com/MarlonJD/mvvm_starter)

## Use in Codex

Clone the repository and link the skill into your user skills directory.

```sh
git clone https://github.com/MarlonJD/flutter-awesome-skills.git
cd flutter-awesome-skills
mkdir -p "$HOME/.agents/skills"
ln -s "$PWD/skills/flutter-awesome-skills" "$HOME/.agents/skills/flutter-awesome-skills"
```

For a project-scoped installation, copy the complete `skills/flutter-awesome-skills` folder into that project's `.agents/skills/` instead. Start a new Codex session and invoke `$flutter-awesome-skills`. Agents that read the Agent Skills format can use the same folder. [Codex skill discovery](https://learn.chatgpt.com/docs/build-skills)

If your client already exposes the official Dart and Flutter MCP server, the skill uses it for both SDKs. For a new Codex registration, run `codex mcp add dart -- dart mcp-server --enable cli` with your project's Flutter SDK on PATH. The CLI tool category exposes project creation and tests on SDKs that omit them from the default tool list. Use `dart mcp-server --help` to check your SDK's options. The agent can also run the equivalent Flutter commands. [Official Flutter tooling](https://docs.flutter.dev/ai/tools#dart-and-flutter-mcp-server)

## Create a project

> Use $flutter-awesome-skills to create an Android and iOS app called field_notes. Build a visit form and an equipment note. Both unfinished drafts should survive an interruption. Keep the single-use entry code transient.

The agent generates the native hosts with the installed Flutter SDK, wires the first user journey and tests its state lifetimes. An existing Flutter app enters the workflow at the feature step. [Project creation example](skills/flutter-awesome-skills/references/start-a-project.md)

## What the skill covers

| Decision | Guide |
| --- | --- |
| Wiring the View, ViewModel, repository and data sources | [Feature architecture](skills/flutter-awesome-skills/references/architecture.md) |
| Choosing and placing direct pub.dev dependencies | [Package map and import checker](skills/flutter-awesome-skills/references/packages.md) |
| Distinguishing a restorable draft from a request, secret or saved record | [State lifetimes and route setup](skills/flutter-awesome-skills/references/restoration.md) |
| Checking Back, process recreation and deliberate cold starts | [Verification](skills/flutter-awesome-skills/references/verification.md) |

## Test this repository

Run `python3 tool/verify.py` with Flutter on PATH. It generates a design-neutral app and a Material form example, tests their routes and checks package boundaries. CI exercises Flutter 3.44.8 with the pinned test dependencies and the current stable Flutter SDK with freshly resolved packages (`--fresh`). For a local run on the pinned SDK, `--offline` uses the pub cache. [Evaluation scenarios and findings](evals/README.md)

[MIT license](LICENSE)
