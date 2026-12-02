"""Test an installed copy of the skill in a freshly generated Flutter app."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills" / "flutter-awesome-skills"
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


def create_app(folder, name):
    app = folder / name
    run(["flutter", "create", "--empty", "--platforms=android,ios",
         "--no-pub", f"--project-name={name}", str(app)], folder)
    return app


def runtime_dependencies(app):
    result = subprocess.check_output(["flutter", "pub", "deps", "--json"], cwd=app)
    packages = json.loads(result)["packages"]
    root = next(package for package in packages if package["kind"] == "root")
    return set(root["directDependencies"])


def check_first_screen(workspace, installed, offline):
    app = create_app(workspace, "field_guide")
    shutil.copytree(ROOT / "evals/first_screen", app, dirs_exist_ok=True)
    (app / "lib/app").mkdir(exist_ok=True)
    shutil.copyfile(installed / "assets/routing/router.dart", app / "lib/app/router.dart")
    manifest = app / "pubspec.yaml"
    manifest.write_text(manifest.read_text().replace(
        "  uses-material-design: true", "  uses-material-design: false"))
    flags = ["--offline"] if offline else []
    run(["flutter", "pub", "add", *flags, "go_router"], app)
    unused = runtime_dependencies(app) & {"material_ui", "cupertino_ui", "cupertino_icons"}
    if unused:
        run(["flutter", "pub", "remove", *flags, *sorted(unused)], app)
    direct = runtime_dependencies(app)
    if direct != {"flutter", "go_router"}:
        raise ValueError(f"Unexpected direct dependencies in the first screen: {sorted(direct)}")
    run(["dart", "format", "--output=none", "--set-exit-if-changed", "lib", "test"], app)
    run(["flutter", "analyze", "--no-pub"], app)
    run(["flutter", "test", "--no-pub", "--reporter", "expanded"], app)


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
                  "import 'package:material_ui/material_ui.dart';\n"
                  "final source = TrailRemoteSource();\n", encoding="utf-8")
    repository = app / "lib/features/notes/data/invalid_repository.dart"
    repository.write_text("import 'package:http/http.dart';\n"
                          "export 'package:flutter/cupertino.dart';\n", encoding="utf-8")
    bad = subprocess.run(command, cwd=tool, capture_output=True, text=True)
    observed = {line.split(": ", 1)[0] for line in bad.stderr.splitlines()}
    expected = {
        f"lib/features/notes/presentation/{file.name}:{line}"
        for file, lines in ((view, [2, 3, 4]), (vm, [1, 2, 3, 4])) for line in lines
    }
    expected.add("lib/features/notes/data/invalid_repository.dart:1")
    expected.add("lib/features/notes/data/invalid_repository.dart:2")
    if bad.returncode != 1 or observed != expected:
        raise AssertionError(f"Unexpected boundary diagnostics: {bad.stderr}\n{bad.stdout}")
    print(f"Rejected all {len(expected)} seeded import violations.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--offline", action="store_true", help="Use the existing pub cache.")
    mode.add_argument("--fresh", action="store_true",
                      help="Resolve on this SDK using a newly generated application manifest.")
    args = parser.parse_args()
    pub_flags = ["--enforce-lockfile"] + (["--offline"] if args.offline else [])
    with tempfile.TemporaryDirectory(prefix=f"{SKILL.name}-consumer-") as temp:
        workspace = Path(temp).resolve()
        installed = workspace / ".agents" / "skills" / SKILL.name
        shutil.copytree(SKILL, installed, ignore=shutil.ignore_patterns(".dart_tool", "build"))
        check_links(installed)
        tool = installed / "scripts/boundaries"
        if args.fresh:
            (tool / "pubspec.lock").unlink()
        run(["dart", "pub", "get", *([] if args.fresh else pub_flags)], tool)
        run(["dart", "format", "--output=none", "--set-exit-if-changed", "bin"], tool)
        run(["dart", "analyze"], tool)
        with tempfile.TemporaryDirectory(dir=workspace) as first:
            check_first_screen(Path(first), installed, args.offline)
        app = create_app(workspace, "mvvm_skill_probe")
        ignore = [".dart_tool", "build"]
        if args.fresh:
            ignore.extend(["pubspec.yaml", "pubspec.lock"])
        shutil.copytree(CONSUMER, app, dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns(*ignore))
        shutil.copyfile(installed / "assets/routing/router.dart", app / "lib/app/router.dart")
        shutil.copytree(installed / "assets/restoration", app / "lib/core/restoration")
        configure_example_ios_host(app)
        if args.fresh:
            run(["flutter", "pub", "add", "go_router", "get_it", "material_ui"], app)
        else:
            run(["flutter", "pub", "get", *pub_flags], app)
        run(["dart", "format", "--output=none", "--set-exit-if-changed", "lib", "test"], app)
        run(["flutter", "analyze", "--no-pub"], app)
        run(["flutter", "test", "--no-pub", "--reporter", "expanded"], app)
        check_boundaries(tool, app)


if __name__ == "__main__":
    main()
