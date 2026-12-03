# Reducing the footprint of the AJUI_flex component

[← README](../../README.md) · [Français](../fr/reduire-empreinte.md)

This guide lists ways to reduce the size of the AJUI_flex component once it is compiled and built, for those who are interested. **None of these options is implemented in this repository**: the project stays as it is (demo, forms and resources included). The gains quoted are **estimates** computed from file sizes, **not measurements made in 4D**; section 4 explains how to measure.

## 1. What AJUI_flex is made of

| Block | Content | Size |
|---|---|---|
| Minimal runtime | `FlexEngine` (27,945 B, 787 lines), `FlexLayout` (5,524 B, 148 l.), `FlexLayout_formObjects` (504 B, called by `FlexLayout.4dm` line 43) | **33,973 B, 951 l.** |
| Project files | `AJUI_flex.4DProject`, `catalog.4DCatalog`, `settings.4DSettings` (declares the `flex` namespace), `folders.json` | 1,254 B |
| Demos, guide, bench | 24 files: forms `FlexDemo`, `FlexDemoNested`, `FlexGuide` (20,199 B), class `FlexGuideState` (21,991 B), methods `FlexDemo*`, `FlexGuide_*`, `FlexLayout_demo*`, `FlexLayout_guide`, `FlexEngine_bench`, `FlexEngine_runFixture`, `FlexBench_tree` | **57,860 B, 1,812 l.** |
| `Resources/` | 5 × `FlexGuide.xlf` (95,811 B) and `fixtures/flex-fixture.json` (4,467,919 B) | **4,563,730 B** |
| Outside the project (never in a build) | `tests/` 3,275,511 B (incl. `holdout-seed777.json`, 3.18 MB), `docs/` 65,273 B, `tools/` 58,786 B | — |

`Project/` total: 31 files, 93,087 B, 2,814 lines.

Shared methods (`//%attributes = {"shared":true}`): `FlexLayout_demo`, `FlexLayout_demoNested`, `FlexLayout_guide`,
`FlexEngine_bench`, `FlexEngine_runFixture`. All the others are `invisible`. The engine is only reachable through the classes,
via the `flex` namespace: `cs.flex.FlexEngine`, `cs.flex.FlexLayout` (`Project/Sources/settings.4DSettings`,
`component_classStore_name="flex"`). `cs.flex.FlexGuideState` is exposed too, since all the component's classes are.

The fixture is about 98 % of `Resources/`. It is only read by `FlexEngine_runFixture`
(`File("/RESOURCES/fixtures/flex-fixture.json")`, line 8) and by the Python scripts in `tests/`.

"Minimal runtime" means what a host needs to use the component; "demo" means what is only useful to show or test it.

## 2. What the 4D v21 documentation says (and what it does not)

Paths refer to the 4D v21 documentation available in the working environment (`docs/` folder).

**What it says**

- **Content of a compiled component** (`docs/Desktop/building.md`, § "Build component"): the folder `<destination>/Components/<Name>.4dbase/Contents/` holds the `.4DZ` (the compiled structure), a `Resources` folder ("any associated Resources are automatically copied into this folder") and an `Info.plist`. § "Build compiled structure" describes the `.4DZ` as "essentially a zipped (packed) version of the project folder".
- **What the host sees** (`docs/Extensions/develop-components.md`, § "Protection of components: compilation"): for a compiled component, only the shared methods, classes and functions are visible; "the other project methods of the matrix project will never appear". They are hidden, but the doc does not say they are removed from the `.4DZ`.
- **Sharing methods** (§ "Sharing of project methods"): a method can only be called by the host if "Shared by components and host project" is checked (`shared` attribute).
- **Sharing classes** (§ "Sharing of classes"): classes are only exposed if a namespace is declared. A class or function prefixed with `_` is "hidden": it no longer shows in code completion but can still be used by name. It is therefore not a way to reduce size.
- **Forms** (§ "Use of forms"): only project forms can be used; "inside a component, referencing a host project form using `DIALOG` or `Open form window` will throw an error": a form called by the component must belong to the component. Conversely, a host opens its own forms without difficulty, and they can use the component's classes.
- **No sub-components.** "a component cannot use "sub-components" itself" (`docs/Extensions/develop-components.md`, § Basics) and, at build time, "Any other components and/or plugins folders are not copied (a component cannot use plug-ins or other components)" (`docs/Desktop/building.md`, § Build component). AJUI_flex has no dependency itself; this point concerns AJUI_Alignment, which depends on it.
- **Dependencies** (`docs/Project/components.md`): a local component declared in `dependencies.json` is looked up at the same level as the project folder (§ "Local components"); elsewhere, `environment4d.json` gives a relative path (relative to that file) or an absolute one (§ "Customizing component paths", "Relative paths vs absolute paths"). For GitHub, the release is a ZIP archive that the maintainer assembles (§ "Configuring the GitHub repository"): its content is entirely under your control.
- **Component / host detection**: `Structure file` compared with `Structure file(*)` (`docs/commands-legacy/structure-file.md`, example 2: "True if method is called from a component"); `COMPONENT LIST` (`docs/commands-legacy/component-list.md`); `Is compiled mode` (`docs/commands-legacy/is-compiled-mode.md`) only tells compiled from interpreted.
- **Code completion file**: with the option "Generate syntax file for code completion when compiled" (`docs/settings/general.md`) and a declared namespace, a JSON file is created in `Resources/en.lproj` (`docs/Extensions/develop-components.md`, § "Code completion for compiled components"). It is therefore added to the component's Resources.

**What it does not say**

- **No native mechanism to exclude forms, methods or files from `Resources/`** when building a component is described in the embedded documentation. `docs/Desktop/building.md` only offers "Build compiled structure", "Include related folders" (compiled structure) and "Build component".
- **No preprocessor**: the documentation describes no conditional compilation. The "compiler directives" it mentions (`docs/Concepts/interpreted.md`) are for variable typing.
- **Effect of compilation on size** of forms and Resources: not quantified. The only hint: Resources are copied as-is next to the `.4DZ`.
- **`buildApp.4DSettings`**: the embedded doc refers (`docs/Desktop/building.md`, § "buildApp.4DSettings"; `docs/commands-legacy/build-application.md`) to the external page "4D XML Keys BuildApplication" (doc.4d.com). **That page could not be consulted** for this guide, so it cannot be claimed that no exclusion key exists. Check it before concluding.
- **Build4D** (`https://github.com/4d-depot/Build4D`, mentioned in `docs/Desktop/building.md`): its page could not be read (empty content); its possible exclusion options are unknown.

## 3. Options

They can be combined (A then B, for example). All aim at the same goal: the built component should only contain aJUI_flex's minimal runtime (`Classes/FlexEngine.4dm`, `Classes/FlexLayout.4dm`, `Methods/FlexLayout_formObjects.4dm`, plus `Project/AJUI_flex.4DProject`, `Sources/catalog.4DCatalog`, `Sources/settings.4DSettings`).

### Option A: move the fixture out of `Resources/`

- **Principle**: `Resources/fixtures/flex-fixture.json` (4.47 MB) is only used to validate the engine. Putting it outside the `Resources/` folder keeps it from being copied next to the `.4DZ` (`docs/Desktop/building.md`, § "Build component").
- **Audience**: everyone; it is the biggest gain for little effort.
- **Steps**
  1. Move the file out of `Resources/`, for example to `tests/fixtures/flex-fixture.json` (the folder already holds `holdout-seed777.json`).
  2. Update the references found with `rg "flex-fixture"`: `tests/run_fixture_mini4d.py` (line 6), `tests/reduce.py` (line 39), `tests/tools/package.json` (`measure` script), `docs/en/testing.md` and `docs/fr/testing.md` (lines 8 and 30), `README.md` and `README.fr.md` ("Repository layout" list).
  3. `FlexEngine_runFixture` reads `File("/RESOURCES/fixtures/flex-fixture.json")` (line 8): in a component, `/RESOURCES` is its own Resources. Make that method part of a **test project** (a host that holds the fixture in its own `Resources/`), or pass it the file path as a parameter. Note that `FlexEngine_runFixture` is a documented shared method (`docs/en/testing.md`); changing its signature changes the public API.
  4. Rerun `python3 tests/run_fixture_mini4d.py` (expected: 2342/2342).
- **Estimated gain** (sum of file sizes, **an estimate, not a 4D measurement**): `Resources/` from 4,563,730 B to 95,811 B (−98 %). No gain on `Project/`.
- **Risks**: the "1105/1105 in 4D" validation (README) loses its usual path until the method is moved; test paths to fix.
- **Testable outside 4D**: the mini4d scripts once paths are fixed. **Not testable without 4D**: `FlexEngine_runFixture` in its new location.

### Option B: a separate demo host project

- **Principle**: the component only contains the runtime; the demo, its forms, the `.xlf` files and the tests live in a **second 4D project** (a host) that depends on the component. The component then ships nothing of the demo, without any specific build key, and the demo stays complete when the host is launched on its own. The host's forms use the component's classes through its namespace (`docs/Extensions/develop-components.md`, § "Sharing of classes"; "Use of forms").
- **Audience**: maintainers who want a lasting separation without relying on a build feature.
- **Steps**
  1. Create a second 4D project (demo host), for example `demo/` in the repository, or a neighbouring repository.
  2. Move into it: the forms `FlexDemo`, `FlexDemoNested`, `FlexGuide`; the class `FlexGuideState`; the methods `FlexDemo*`, `FlexGuide_*`, `FlexLayout_demo`, `FlexLayout_demoNested`, `FlexLayout_guide`, `FlexEngine_bench`, `FlexEngine_runFixture`, `FlexBench_tree`; the `FlexGuide.xlf` files; the fixture.
  3. In the demo project, replace `cs.FlexLayout` with `cs.flex.FlexLayout` (the component's namespace); AJUI_Alignment's `FlexGuide` already uses that form.
  4. Declare the component in `demo/Project/Sources/dependencies.json`: `{"dependencies": {"AJUI_flex": {}}}`. If both folders are siblings (same level), that is enough (`docs/Project/components.md`, § "Local components"). If the demo lives in `demo/` inside the repository, add an `environment4d.json` with a relative path, for example `{"dependencies": {"AJUI_flex": "../.."}}` (relative to that file). The current `.gitignore` ignores `environment4d.json`: add an exception for this file.
  5. Update the test paths (`tests/run_flexguide_tests.py`, `tools/*.py`): the engine stays in `Project/Sources/Classes`, the demo moves under `demo/`. `run_flexguide_tests.py` must declare `cs.flex` as the AJUI_Alignment version does.
  6. Update `README*`, `docs/*/demos.md`, `docs/*/getting-started.md`, `docs/*/testing.md`: the methods `FlexLayout_demo`, `FlexLayout_demoNested` and `FlexLayout_guide` can no longer be called from an arbitrary host.
- **Estimated gain** (sum of file sizes, **an estimate, not a 4D measurement**): `Project/` from 93,087 B to about 35 KB (−62 %); `Resources/` from 4.56 MB to 0 (with option A, the fixture follows the demo).
- **Risks**: Change of the shared API (`FlexLayout_demo*`, `FlexLayout_guide`, documented in `docs/*/demos.md`): to flag as a breaking change. Method names, test paths and `.gitignore` to adapt. The FlexGuide language preference (`FlexGuide.json`) keeps its code; in a host, `Folder(fk user preferences folder)` is used without `*` and `Localized string` reads the host's Resources, which makes those points more ordinary (but still untested in 4D).
- **Testable outside 4D**: the mini4d suites and the checkers once paths are fixed. **Not testable without 4D**: loading the component from the demo project (`dependencies.json` / `environment4d.json`), opening the moved forms, `Localized string` in the host.

### Option C: whitelist build script

- **Principle**: since the embedded documentation describes no exclusion at build time, a small script (for example `tools/build_lean.py`, to be written) copies **only** the listed files into an output folder; that folder is then opened in 4D and compiled (`docs/Desktop/building.md`, § "Build component") or zipped for a GitHub release (`docs/Project/components.md`, § "Configuring the GitHub repository"). The repository keeps its current layout.
- **Audience**: maintainers who want to keep a single source project, or who publish through GitHub releases.
- **Steps**
  1. Write the script: Whitelist: `Project/AJUI_flex.4DProject`, `Project/Sources/catalog.4DCatalog`, `Project/Sources/settings.4DSettings`, `Project/Sources/Classes/FlexEngine.4dm`, `Project/Sources/Classes/FlexLayout.4dm`, `Project/Sources/Methods/FlexLayout_formObjects.4dm`, `LICENSE`. No `folders.json` (it lists absent methods).
  2. Add a check to it: a test that checks that `FlexDemo`, `FlexGuide` and `FlexLayout_guide` are absent from the copied files can be written in Python and run outside 4D.
  3. Run the script, open the produced folder in 4D, compile and build the component (section 4 below), or zip the folder for the release.
  4. Document the command in the README (publishing step).
- **Estimated gain** (**an estimate, not a 4D measurement**): same effect on the shipped component as option B: `Project/` of about 35 KB and an empty `Resources/` (−62 % and −100 %).
- **Risks**: the shipped project is a derived copy: it must be regenerated after every change; the mini4d tests do not run it, they work on the full project; if the whitelist forgets a file (for example `FlexLayout_formObjects` for AJUI_flex), the component fails to compile or to run.
- **Testable outside 4D**: the list of copied files and the absence of demo references. **Not testable without 4D**: compiling and loading the generated component.
- Variant: if the external page "4D XML Keys BuildApplication" or Build4D offers an exclusion (see section 2, unverified), it would replace the script.

### Option D: runtime guards (complement)

- **Principle**: do not start the demo when the code runs as a component, with `Structure file#Structure file(*)` (`docs/commands-legacy/structure-file.md`, example 2) or by testing for the component with `COMPONENT LIST` (`docs/commands-legacy/component-list.md`).
- **Audience**: those who keep the demo inside the component and only want to avoid side effects (automatic start, menus).
- **Steps**: at the top of the start-up methods, return immediately if `Structure file#Structure file(*)` is true.
- **Estimated gain**: **none** on size (the code stays in the `.4DZ`).
- **Risks**: a false sense of optimisation. AJUI_flex has no start-up method: little value.
- **Testable outside 4D**: no (structure commands are not emulated by mini4d). **Not testable without 4D**: the result of `Structure file` in a host and in a component.

## 4. Measuring the real size

The figures above are sums of source file sizes. To get the real size of a variant:

1. In 4D, open the component project (or the copy produced by option C) and compile it (`docs/Project/compiler.md`).
2. In the application builder (`docs/Desktop/building.md`), "Compiled structure" tab: check **Build component**, name the component, pick the destination folder. The `BUILD APPLICATION` command (`docs/commands-legacy/build-application.md`) can do it by code with a `buildApp.4DSettings` file.
3. In `<destination>/Components/AJUI_flex.4dbase/Contents/`, note the size of the **`AJUI_flex.4DZ`** file, of the **`Resources/`** folder (including the code completion file, if any, in `Resources/en.lproj`, section 2), and of `Info.plist`.
4. Repeat for each variant (current state, option A, B, C) and compare the `.4DZ` + `Resources/` total.
5. Write the measured values here, replacing the estimates.

Measured values depend on the 4D version, on the `.4dz` compression mode (`UseStandardZipFormat`, `docs/Desktop/building.md`) and on the platform: record them with the 4D version used.

## 5. Sources and limits

- Figures: sizes and line counts of the repository files at the time of writing (branch `feat/flexguide-language-memory`), without compilation.
- Embedded 4D v21 documentation: paths cited section by section above.
- Not consulted: the external page **"4D XML Keys BuildApplication"** (doc.4d.com) and the content of **Build4D**. A file exclusion key may exist there.
- Nothing in this guide was run in 4D. None of the options is implemented in this repository.
