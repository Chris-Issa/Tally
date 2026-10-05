# Sameer Chris Issa's Intro Course App

Build an iOS app of your choice with SwiftUI. The [Requirements Overview](https://outline.aet.cit.tum.de/doc/requirements-overview-x7JB8MEFdE) defines what your app and development process must demonstrate. Document your app's problem, models, and design decisions here. After the Day 1 draft, track user stories, acceptance criteria, and tasks in GitLab. Your tutor tracks requirement statuses in your Outline student record; ask them to check work as it becomes ready.

**Submission deadline:** October 13, 2026 at 20:00 CEST (Europe/Berlin)

The app and documentation on `main` at that time count. Your GitLab issues, merge requests (MRs), and peer reviews also count. App changes in an open or approved MR are not on submitted `main` until you merge them. Request review early, address feedback, and merge approved work yourself.

## Get started

First check the tools in the [development guide](docs/development.md), then follow **Day 1: Make your first merge request** to clone this repository and practice the GitLab workflow. From the repository folder, generate the project and open it in Xcode:

```sh
xcodegen generate
open IntrocourseApp.xcodeproj
```

In Xcode, choose a simulated iPhone as the run destination and click Run. Your app opens in Device Hub. If you rename the project, update the open command above. The starter screen only checks that the project launches. Replace it with your own app. Use the **Course work** issue board to follow the daily issues and plan your own stories. For app changes, open focused MRs from linked issues or tasks, make them easy to test, and merge only after tutor approval and passing checks.

## About me

> TODO: Introduce yourself in one or two sentences for the Day 1 Git exercise.

I'm Chris, a Management and Technology student at TUM specializing in Computer Engineering. I'm also a music producer and artist manager who runs my own studio called Equinox, and I'm here to learn how to build real apps for the people I work with.

## App and users

> TODO: Name the people your app serves, the problem they face, and the outcome you want to improve. Keep this about the user's problem, not a feature list.

### User stories

> TODO: On Day 1, draft brief stories for your main user tasks here. On Day 2, create the GitLab issues and replace the drafts with links. Keep acceptance criteria, priority, estimates, and work breakdown in GitLab rather than duplicating them here.

## Domain model

> TODO: Define the domain terms that matter to your stories. Embed the analysis object model below. Commit both its editable source and a PNG or JPEG export in `diagrams/`.

| Term | Meaning in this app |
|------|---------------------|
| TODO | Replace with a domain term. |

<!-- Add the exported image here, for example: ![Analysis object model](diagrams/aom.png) -->

## Design and architecture

> TODO: Embed the subsystem diagram below and explain how a main user action moves through the app. Name who owns the relevant state and rules, how data and actions cross boundaries, and where saved state, the web API, and the Swift package fit. Describe the code that actually exists. Keep the editable diagram source and an image export in `diagrams/`.

<!-- Add the exported image here, for example: ![Subsystem decomposition](diagrams/subsystems.png) -->

### User experience

> TODO: Link the Human Interface Guidelines that shaped your navigation, feedback, and accessibility choices. For each, name what you changed in the app and why it helps your users. Explain what a user should find after reopening the app, or why a stateless experience makes sense if you and your tutor agreed on one.

### Data and dependencies

> TODO: Name the web API and why its data belongs in your app. Explain the loading, error, and retry behavior. Name and link the remote Swift package, describe the feature that uses it, and explain why adding this dependency is worthwhile.

## Build and test

> TODO: Add any app-specific setup needed after `xcodegen generate`, without committing secrets. Give a tutor concrete steps to check your main user flows, what should survive relaunch, a failed request and retry, light and dark appearance, and larger text. Record what you actually tested.

## Generative AI use

> TODO: Say whether GenAI materially influenced a decision or produced work you kept. If it did, name the tool and model when available, what you used it for, what it affected, and how you checked the result. If it did not, say so briefly. Follow the [course guidance on transparent GenAI use](https://outline.aet.cit.tum.de/doc/guidelines-for-transparent-use-of-generative-ai-UGJcMrOa3N).
