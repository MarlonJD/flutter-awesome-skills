"""Test an installed copy of the skill in a freshly generated Flutter app."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills" / "flutter-mvvm"
CONSUMER = ROOT / "evals" / "consumer"


def run(args, cwd):
    print("$", " ".join(map(str, args)), flush=True)
    subprocess.run(args, cwd=cwd, check=True)


def check_links(folder):
    for guide in folder.rglob("*.md"):
        for target in re.findall(r"\[[^\]]+\]\(([^)]+)\)", guide.read_text(encoding="utf-8")):
            url = urlsplit(target)
            if url.scheme or not url.path:
                continue
            file = (guide.parent / unquote(url.path)).resolve()
            if not file.is_relative_to(folder) or not file.is_file():
                raise ValueError(f"{guide.name} has an unavailable installed resource: {target}")


def configure_example_ios_host(app):
    storyboard = app / "ios/Runner/Base.lproj/Main.storyboard"
    tree = ElementTree.parse(storyboard)
    controllers = tree.findall(".//viewController[@customClass='FlutterViewController']")
    if len(controllers) != 1:
        raise ValueError("Expected one FlutterViewController in the generated iOS host.")
    controllers[0].set("restorationIdentifier", "notes_root")
    tree.write(storyboard, encoding="UTF-8", xml_declaration=True)
    if shutil.which("xcrun"):
        run(["xcrun", "ibtool", "--target-device", "iphone",
             "--minimum-deployment-target", "15.0", "--compile",
             app.parent / "Main.storyboardc", storyboard], app)


def check_boundaries(tool, app):
    command = ["dart", "run", "bin/check.dart", str(app)]
    run(command, tool)
    # Introduce forbidden direct, conditional, re-export and relative dependencies.
    view = app / "lib/features/notes/presentation/boundary_probe.dart"
    view.write_text(
        "import 'package:flutter/widgets.dart'\n"
        "    if (dart.library.io) 'package:http/http.dart';\n"
        "export '../data/notes_repository.dart';\n"
        "import '../../../app/di.dart';\n",
        encoding="utf-8",
    )
    vm = view.with_name("probe_view_model.dart")
    adapter = app / "lib/features/notes/data/trail_remote_source.dart"
    adapter.write_text("class TrailRemoteSource {}\n", encoding="utf-8")
    vm.write_text("import 'package:get_it/get_it.dart';\n"
                  "import 'package:go_router/go_router.dart';\n"
                  "import '../data/trail_remote_source.dart';\n"
                  "final source = TrailRemoteSource();\n", encoding="utf-8")
    repository = app / "lib/features/notes/data/invalid_repository.dart"
    repository.write_text("import 'package:http/http.dart';\n", encoding="utf-8")
    bad = subprocess.run(command, cwd=tool, capture_output=True, text=True)
    observed = {line.split(": ", 1)[0] for line in bad.stderr.splitlines()}
    expected = {
        f"lib/features/notes/presentation/{file.name}:{line}"
        for file, lines in ((view, [2, 3, 4]), (vm, [1, 2, 3])) for line in lines
    }
    expected.add("lib/features/notes/data/invalid_repository.dart:1")
    if bad.returncode != 1 or observed != expected:
        raise AssertionError(f"Unexpected boundary diagnostics: {bad.stderr}\n{bad.stdout}")
    print("Rejected all seven seeded import violations.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--offline", action="store_true", help="Use the existing pub cache.")
    args = parser.parse_args()
    pub_flags = ["--enforce-lockfile"] + (["--offline"] if args.offline else [])
    with tempfile.TemporaryDirectory(prefix="flutter-mvvm-consumer-") as temp:
        workspace = Path(temp).resolve()
        installed = workspace / ".agents/skills/flutter-mvvm"
        shutil.copytree(SKILL, installed, ignore=shutil.ignore_patterns(".dart_tool", "build"))
        check_links(installed)
        tool = installed / "scripts/boundaries"
        run(["dart", "pub", "get", *pub_flags], tool)
        run(["dart", "format", "--output=none", "--set-exit-if-changed", "bin"], tool)
        run(["dart", "analyze"], tool)
        app = workspace / "mvvm_skill_probe"
        run(["flutter", "create", "--empty", "--platforms=android,ios",
             "--no-pub", "--project-name=mvvm_skill_probe", str(app)], workspace)
        shutil.copytree(CONSUMER, app, dirs_exist_ok=True)
        shutil.copytree(installed / "assets/restoration", app / "lib/core/restoration")
        configure_example_ios_host(app)
        run(["flutter", "pub", "get", *pub_flags], app)
        run(["dart", "format", "--output=none", "--set-exit-if-changed", "lib", "test"], app)
        run(["flutter", "analyze", "--no-pub"], app)
        run(["flutter", "test", "--no-pub", "--reporter", "expanded"], app)
        check_boundaries(tool, app)


if __name__ == "__main__":
    main()
