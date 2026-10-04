# Development guide

Use the daily GitLab issues for the guided exercises. This page is a reference when you need to set up your Mac, change the project, or unblock a merge request (MR).

## Set up your Mac

Use the macOS and Xcode versions specified for this course. Launch Xcode once, then install iOS platform support and a simulated iPhone runtime if Xcode asks for them. You can manage both in [Xcode’s Components settings](https://developer.apple.com/documentation/xcode/downloading-and-installing-additional-xcode-components). Install [SF Symbols](https://developer.apple.com/sf-symbols/) for design work. Git is required. A graphical Git client and VS Code are optional.

Install [XcodeGen](https://github.com/yonaskolb/XcodeGen/releases) and [SwiftLint](https://github.com/realm/SwiftLint/releases) from their release pages, or use Homebrew:

```sh
brew install xcodegen swiftlint
xcodegen version
swiftlint version
```

In Xcode, choose a simulated iPhone from the run-destination menu and click Run. The app opens in [Device Hub](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices), where you can interact with it. Device Hub’s [settings](https://developer.apple.com/documentation/xcode/configuring-the-environment-of-a-simulated-device) let you check appearance and text size.

The Day 1 Git issue has the clone and first-commit steps. Keep working in that same repository throughout the course. Apple’s [Develop in Swift Tutorials](https://developer.apple.com/tutorials/develop-in-swift) are a reference for SwiftUI, data modeling, and building an app. Use the chapters that help with your own feature.

## Work with XcodeGen and SwiftLint

`project.yml` defines the Xcode project. The generated `.xcodeproj` is ignored by Git. From the repository root, run `xcodegen generate` after editing `project.yml`, adding or moving Swift files, changing source folders, or switching to a branch with different files. Then open your generated `.xcodeproj` and build in Xcode. A stale generated project can omit new files.

The app target uses Swift 6 and treats Swift compiler warnings as build errors. Use Xcode's diagnostic to fix the code rather than changing those settings. Ask your tutor if a warning points to generated code or a dependency.

Enable the included local hooks once from the repository root with `git config core.hooksPath .githooks`. They regenerate the project after a checkout or merge and check SwiftLint before a commit. If a hook cannot find a tool or generation fails, run the relevant command in Terminal and fix the error before committing. Hooks are a local aid, not a substitute for a build or the GitLab pipeline.

Run `swiftlint lint --strict --config .swiftlint.yml` from the repository root to see lint findings. For fixes SwiftLint can apply automatically, run `swiftlint lint --fix --config .swiftlint.yml`. This changes source files, so review `git diff` afterward. Some findings need a code change or a design decision, and `--fix` can exit successfully while those findings remain. Run the strict lint command again, fix anything left, and build and test the changed flow.

The build, hooks, and CI check code but do not rewrite it. The course owns `.swiftlint.yml`; do not edit it. Do not add disable directives to bypass a rule. If a finding looks incorrect, show your tutor the code and diagnostic so the course policy can be checked. Fix ordinary findings in code.

## Add a Swift package

Choose a maintained remote package that serves a real app feature. Check its license and compatibility. Declare it in the top-level `packages` map of `project.yml` with an `exactVersion` or commit `revision`, then link the product in your app target's `dependencies`. Replace all example names and values below with those of your chosen package:

```yaml
packages:
  ExamplePackage:
    url: https://github.com/OWNER/REPOSITORY
    exactVersion: 1.2.3

targets:
  IntrocourseApp:
    dependencies:
      - package: ExamplePackage
        product: ExampleProduct
```

Add these entries to your existing `project.yml`. Do not replace its other target settings with the shortened example. If you renamed the target, use its current name. The package name and product can differ. The [XcodeGen project specification](https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md#swift-package) shows the full syntax. Add the package in `project.yml`, not only through Xcode, because the generated project is not committed. Run `xcodegen generate`, build and try the feature, then commit the spec and code that uses the package in a focused MR. Explain the choice in your README.

If you rename your app, make it a separate small change. Rename the app type, Swift file, and source folder, then update `name`, target name, source and Info.plist paths, display and product names, and the first `groupOrdering` entry in `project.yml`. Keep the assigned bundle identifier: it identifies your app independently of its name. Run `xcodegen generate`. Remove the old generated `.xcodeproj` in Finder, open the new project, and update your README build command. Build before requesting review. Ask your tutor to check the rename if you are unsure which settings to change.

## Apple team access

You can complete the Intro Course using a simulated iPhone. You do not need an Apple team invitation or a registered device. Course Apple team access and device registration will be arranged in the project phase. Running this app on a physical iPhone requires iOS 27 or later.

## Work with GitLab

Use **Plan → Issue boards → Course work** to see course issues and your app stories. Move work to **In Progress** when you start, **In Review** when its result is ready, **Blocked** when you cannot continue, and **Done** when the outcome is complete. Explain blockers in an issue comment. If a story needs several MRs, keep it open until the last part is merged.

Start each focused app change from a linked issue or task. Use an MR title like `#<issue-or-task number>: <result of this change>`. Keep the MR in Draft until it builds and its description tells a reviewer what changed and how to test it. Use `Closes #<number>` only when this MR finishes the work item. Otherwise use `Related to #<number>`. Add your tutor as reviewer and post the MR link with a short description in your tutor group's Slack channel. Answer review comments, push fixes to the same branch, and request another look after changes. Merge yourself after tutor approval, a passing pipeline, and resolved discussions. The MR template is the checklist for each change.

## If your MR has a merge conflict

A conflict means Git cannot combine two changes automatically. Resolve it on **your MR branch**, not on `main`. Preserve the intended behavior of both changes rather than choosing a side by its position.

1. Commit or stash unfinished work. In Xcode, choose **Integrate → Fetch Changes**. In the Source Control navigator's **Repositories** tab, switch to your MR branch. Control-click `origin/main` under **Remotes** and choose **Merge “origin/main” into [your branch]**.
2. Compare the conflicting versions in Xcode. Choose or edit the result that keeps the intended behavior, then inspect the complete file and click **Merge**. Run `xcodegen generate` from the repository root, build, and test the affected flows and previews.
3. Finish the merge commit if Xcode leaves it pending, push your branch, and check the MR again. Confirm the conflict is gone, the pipeline passes, and your tutor reviews the updated result before you merge the MR.

If Xcode cannot start the merge, ask your tutor for help. From your repository folder in Terminal, use the exact source branch shown on your MR:

```sh
git fetch origin
git switch YOUR_MR_BRANCH
git merge origin/main
```

If Git stops, resolve the affected files in Xcode and remove all conflict markers. Run `xcodegen generate`, build and test. Add **each** resolved file and finish the merge:

```sh
git add PATH/TO/RESOLVED/FILE.swift
git commit -m "Merge main into YOUR_MR_BRANCH"
git push origin YOUR_MR_BRANCH
```

Replace `YOUR_MR_BRANCH` with the source branch name and `PATH/TO/RESOLVED/FILE.swift` with each file you resolved. If `git switch` says the branch does not exist locally, run `git switch --track origin/YOUR_MR_BRANCH` instead. If the merge went wrong before you committed it, ask your tutor to help abort it rather than resetting `main`. See [Apple's Xcode merge guide](https://developer.apple.com/documentation/xcode/combining-code-changes-in-a-source-control-repository) and [GitLab's conflict guide](https://docs.gitlab.com/user/project/merge_requests/conflicts/).
