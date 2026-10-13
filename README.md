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

In Xcode, choose a simulated iPhone as the run destination and click Run. Your app opens in Device Hub. If you rename the project, update the open command above. Use the **Course work** issue board to follow the daily issues and plan your own stories. For app changes, open focused MRs from linked issues or tasks, make them easy to test, and merge only after tutor approval and passing checks.

## About me

I'm Chris, a Management and Technology student at TUM specializing in Computer Engineering. For almost ten years I've worked independently as a music producer and sound engineer. I run Equinox, my studio in Nazareth, where I cover music production, composition, and arrangement as well as recording, mixing, mastering, distribution, and rights registration. I also manage a small roster of artists.
From 2016 to 2018 I took part in MEET, a selective program in Jerusalem taught by MIT instructors together with the Hebrew University. For my final project there, I co-founded Easy-License, an app that makes getting a driver's license simpler. Since then I have had many home projects, and I've co-developed a game in my ITP course called "Bomber Quest", and I'm now building Equinox into a software platform for independent artists. In this course, I want to learn to build native apps properly, from design to a polished release, with a real team and a real client.
Outside of work, I love cooking at home, DJing, flying planes in War Thunder, and playing Minecraft. Someday I want to do an Ironman.

## App and users
Tally is for independent music producers and sound engineers who quote many clients on different services, often in several currencies.
Every song needs a different mix of services, but the services and the rules behind them often stay the same. Today producers rebuild each quote by hand, work out the currency in their head or through a third-party, and forget to state their terms. That makes quotes slow, different from client to client, and open to disputes over what was agreed.
The outcome Tally aims to improve is that a producer can build a clear, fair quote for a new song in about two minutes.
**Here is how it works.** You set up your usual services once, like recording, mixing, and mastering, each with a price in your preferred currency. For each new song, you tap the services it needs, adjust the amounts if needed, add VAT or a discount, and see the total instantly. The app shows the total in your preferred currency and in the client's currency using today's exchange rate. It adds your fair rules at the bottom, like the deposit and how many revisions are included. You save the quote under the project title, with the client's name below it, and find it later in your list of quotes.

### User stories

1. As a producer, I want to keep a list of my usual services with set prices, so I never retype them for each client.

2. As a producer, I want to pick services for a song, adjust their prices, VAT, or discount for that quote only, and see the total update right away, so I can build a quote in minutes.

3. As a producer, I want to see the total in my client's currency using today's rate, so I do not have to calculate it myself.

4. As a producer, I want to save a quote under the project title and client name and see my past quotes newest first, so I can look up what I offered a client.

5. As a producer, I want to set my deposit, VAT, and terms once in Settings and have every new quote start with them, so I never forget to state the rules we agreed on.

## Domain model
The analysis object model below shows the main terms and how they connect.

| Term | Meaning in this app |
|------|---------------------|
| Service | Something the producer sells. It has a name, an optional detail, a set price, and a number of included revisions. |
| ServiceCatalogue | The producer's list of usual services. This is where services are added, edited, and deleted. |
| Quote | An offer for one project. It holds the project title, an optional client name, extra fields, the date, the items, the VAT choice and rate, the discount, the total, the deposit percent, the terms, and the producer's currency. When the client pays in another currency, it also holds a client conversion: the client currency, the exchange rate, and the date of that rate, always together. The converted total is worked out from the total and the rate, so it is not stored twice. A quote is a contract, so everything is saved as it was when the quote was created and never changes after that. |
| QuoteItem | One service picked for a quote. It copies the service's name, price, and included revisions, so the price can be adjusted for that quote only and later edits to the service do not change saved quotes. |
| ExtraField | A label and value the producer adds to one quote, such as a company tax number. |
| Discount | A reduction on the quote. The producer enters it as a percent, an amount, or the final total, and the app works out the rest. When the client pays in another currency, the final total is entered in the client's currency. It is a calculation, not its own class. |
| VAT | Value added tax on the discounted price. It can be switched off for small businesses that do not charge it. |
| ClientConversion | The client's currency, today's rate from the producer's currency to it, and the date the central bank set that rate. The three are saved together on a quote, and it converts the total into the client's currency. |
| QuoteBook | The saved quotes, listed newest first. The producer can open a quote to read it or delete it. |
| UserSettings | The producer's own details and defaults. This covers their name, business name, email, phone, address, tax number, photo or logo, preferred currency, VAT choice and rate, deposit percent, and terms. |
| Deposit | The share of the total the client pays up front. It is a calculation on the quote, not its own class. |
| Client Currency | The currency the client wants to see the total in. It starts as the producer's own currency. When the client pays in another one, it is saved in the quote's ClientConversion. |

![Analysis object model](diagrams/TallyUML_v_13.10-2.png)

## Design and architecture

![Subsystem decomposition](diagrams/Tally%20Subsystem%20Decomposition.png)

Quote sits at the center of the app. The other parts either feed it or use what it produces. Services provides the Selected Services Service, which gives Quote the services the producer taps for a song, with their names, prices, and included revisions. Preferences provides the User Data Service, which gives Quote the producer's preferred currency, VAT, deposit percent, and terms, so every quote starts with the right defaults and rules. To show the total in the client's currency, Quote asks the Exchange Rate Server outside the app for today's rate through the Currency Rates Service and does the conversion itself. When the producer saves, Quote provides the finished quote through the Generated Quote Service, and Quote Book stores it so the producer can find it later in the list, newest first. Services, Preferences, and Quote Book do not depend on each other for their main work, with two small exceptions: Services shows prices in the preferred currency from Preferences, and Preferences gets the list of currencies from the Exchange Rate Server to pick the preferred currency.

### Building a quote
The Quotes tab lists saved quotes, newest first. The pencil button opens the New Quote sheet. There the producer enters a project title, an optional client name, and any extra fields. "Add Services" opens the saved services with checkmarks, and tapping one adds it to the quote or removes it again. Each item's price can be changed for this quote only. Below the services are the VAT switch and rate, the discount, the deposit, the totals, the client's currency, and the terms.
The sheet owns the quote while it is being built. It keeps the items, the VAT choice, and the discount as view state and works out the subtotal, discount, VAT, and total from them on every change, so the total is never stored twice and cannot drift. Save is available once there is a project title and at least one service, and no price or discount is negative. Saving creates a SwiftData `Quote` with copies of the items and the total, so later changes to a service do not change a quote that was already created. Tapping a saved quote opens a read-only detail screen, and swiping deletes it after a confirmation alert. The sheet and the detail screen share one totals section, so both show the same lines.
Every new quote starts with the VAT switch, VAT rate, deposit percent, and terms set in Settings (`chargesVAT`, `vatPercent`, `depositPercent`, `terms` in `@AppStorage`). A producer who does not charge VAT switches it off once in Settings. They start as VAT on at 19 percent and a 50 percent deposit. On the quote, all of them can be changed for that quote only, so one unusual client does not change the defaults. The VAT rate and the deposit use the same wheel pickers as in Settings. The deposit percent is saved with each quote and shown under the total.

### Showing the total in the client's currency
Under the totals, the producer picks the client's currency. It starts as their own currency, so nothing is converted until they pick another one. The sheet then asks `ClientRate` for the latest rate. While it loads, a spinner shows. Then the total appears in the client's currency, with the rate and the date of that rate, for example "1 EUR = 1.1206 USD, rate of 12 Oct 2026". If the rate cannot be loaded, the sheet shows a message and a Retry button. The converted total is worked out from the loaded rate on every change, so adding a service or changing the discount does not send a new request. `ClientConversion` holds the client currency, rate, and rate date together and does the conversion, so the sheet and the saved quote use the same rule.
With the Final price discount and a loaded rate, the producer types the total the client pays in the client's currency. The app converts it back to the producer's currency, works out the discount from it, and shows under the field how much the discount costs them, VAT included. If the currency of the final price changes, the field is cleared, so a price typed in one currency is never read as another.
A saved quote is a contract and never changes. Saving stores the producer's currency, and when a rate is loaded, also the `ClientConversion` with the client currency, the rate, and its date. The converted total is worked out from the saved total and rate. The list and the detail screen show these saved values, so changing the preferred currency in Settings later does not change quotes that were already created. If no rate is loaded when the producer saves, the quote is saved in their own currency only, and the sheet says so beforehand. That way a quote is never half converted.
The Settings tab holds the producer's details, preferred currency, VAT, deposit, and terms, saved with `@AppStorage` so they survive a relaunch. The preferred currency is picked from the currencies the exchange rate API supports, on a picker screen with search that the New Quote sheet also uses for the client's currency.

### User experience
These pages of Apple's Human Interface Guidelines shaped how the app moves, gives feedback, and works for everyone.

**Navigation**
- [Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars): The app has three tabs for the three things a producer does: Quotes, Services, and Settings. Each tab has its own `NavigationStack`, so moving into a saved quote or the currency picker keeps the producer's place in the other tabs. Quotes is the first tab, because building a quote is the main task.
- [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets): Making a new quote and adding or editing a service open in a sheet with Cancel on the left and Save on the right. It is a short, focused task, and Cancel always leaves without saving anything. Save stays disabled until the input is complete, for example a quote needs a project title and at least one service, so the producer cannot save something half done.
- [Searching](https://developer.apple.com/design/human-interface-guidelines/searching): The currency picker lists about 165 currencies. It has a search field that matches both the name and the code, and an index on the side to jump to a letter, so a producer finds "Swiss Franc" or "CHF" in a second.

**Feedback**
- [Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback): After a service is added, updated, or deleted, or a quote is saved or deleted, a short message like "Quote saved" appears at the top and hides itself after two seconds. It confirms the action without an alert the producer has to close. Totals update as soon as a service, VAT, or discount changes, so the producer sees the effect of each choice right away.
- [Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts): Deleting a saved quote asks first, because a saved quote cannot be brought back. The delete button is marked as destructive. Deleting a service does not ask, because saved quotes keep their own copy of each service.
- [Loading](https://developer.apple.com/design/human-interface-guidelines/loading): While today's rate or the currency list loads, a spinner shows in place of the result. If loading fails, the app says what went wrong, suggests checking the internet connection, and offers a Retry button. On the New Quote sheet it also explains that without a rate the quote is saved in the producer's currency only.
- Empty states: when there are no quotes or services yet, the screen explains what to do first, for example "Add your services in the Services tab", instead of showing an empty list.

**Accessibility**
- [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility): All buttons use a text label, also the icon buttons in the toolbar, so VoiceOver reads "New Quote" or "Add service". A picked service reads as "Selected", and the current currency carries the selected trait. The toast messages are read aloud by VoiceOver, because they would otherwise disappear unnoticed. The profile photo is only decoration, so VoiceOver skips it.
- [Typography](https://developer.apple.com/design/human-interface-guidelines/typography): All text uses system text styles like headline, subheadline, and footnote, so it grows with the producer's Dynamic Type setting. Rows use `Form`, `List`, and `LabeledContent`, which wrap long text instead of cutting it off.
- [Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode): The app uses only system colors like primary, secondary, and the accent tint, so it adapts to light and dark appearance without custom colors.
- Contact fields in Settings use the matching content types and keyboards, so iOS can suggest the producer's name, email, phone, and address.

**After reopening the app**
Everything the producer created is still there. Services and saved quotes are stored with SwiftData. The producer's details, photo, preferred currency, VAT, deposit, and terms are stored with `@AppStorage`. A quote that was being built but not saved is gone, just like in other apps where Cancel discards a draft. Exchange rates and the currency list are not saved on purpose. They are loaded again so a converted price is never based on an old rate, while each saved quote keeps the rate and date it was made with.

### Data and dependencies
Services and saved quotes are SwiftData models (`Service` and `Quote`), so they stay on the phone across relaunches. The producer's details and defaults are small values, so they are stored with `@AppStorage`. Exchange rates come from a web API and are not saved, except for the rate a quote was saved with. The app has one Swift package, PopupView, for the confirmation messages.

#### Web API
The app uses the Frankfurter exchange rate API at https://frankfurter.dev. A producer builds a quote in their own pricing currency, and a client abroad needs to see that quote in theirs. Exchange rates change every day, so they cannot be shipped inside the app, and a stale hard coded rate would put a wrong price on a quote. The API gives the app the day's rate for any pair of currencies, so the producer can pick any target currency and the quote shows the converted price.
I chose Frankfurter because it is free, needs no account and no API key, and allows commercial use. It offers about 165 current currencies. Its rates are daily mid market rates from central banks, not live prices, so the app shows the date of the rate next to a converted price.
The API has no conversion endpoint, so the app fetches the rate and multiplies the price itself. The networking code is in `ExchangeRateService.swift`. It fetches the list of currencies for the picker and the latest rate from the producer's currency to the client's currency. It uses URLSession with async and await, checks the HTTP status, decodes the JSON with Codable, and logs problems with Logger. It lives outside the SwiftUI views.

#### Loading, error, and retry
Request state is held in two `@Observable` types that are separate from the SwiftData models, and the views only read that state. `CurrencyList` holds the list of currencies, and `ClientRate` holds the rate for the quote being built. While a request is running, the screen shows a progress indicator. The currency list is loaded once when the app opens and kept in memory until the app is quit. If it fails, for example with no internet, the currency picker shows a clear message and a Retry button. The rate is loaded each time the client's currency changes on the New Quote sheet. A newer request cancels the one before it, and a cancelled request never shows as an error. If the rate fails, the sheet shows a message and a Retry button. The service uses a session with the cache switched off, so every request asks the server and a converted price never comes from a saved answer on the phone.

#### Swift package
The app uses PopupView by exyte, pinned to version 5.0.8 in `project.yml`. It shows a short message at the top of the screen, like "Service added" or "Quote deleted", that disappears on its own after two seconds. This tells the producer that an action worked without an alert they have to close. iOS has no built-in message like this.
I chose PopupView because it is well maintained, small, and has no other dependencies. It is used in one place, `Toast.swift`, so every screen shows the same message the same way. VoiceOver reads each message aloud.

## Build and test

**Setup.** No setup is needed after `xcodegen generate`. The Frankfurter API needs no account or key, so there are no secrets. Xcode loads the PopupView package by itself the first time the project opens. The build runs SwiftLint, so SwiftLint 0.65.1 or later must be installed (see the [development guide](docs/development.md)). The Mac needs an internet connection for exchange rates.

**Steps to check the app** on a simulated iPhone:
1. **Services.** Open the Services tab. It shows an empty state. Tap +, add "Mixing" for 300 with 2 revisions, and save. A "Service added" message appears. Add "Mastering" for 120. Swipe right on a service to edit it, and swipe left to delete it.
2. **Settings.** Open Settings, enter your name, and set a preferred currency, VAT, deposit, and terms.
3. **Build a quote.** Open Quotes and tap the pencil button. Enter a project title. Save stays disabled until a service is added. Tap Add Services and pick both services. Change the price of one for this quote only. Switch VAT on and off, then try each discount type. The totals and the deposit update after every change.
4. **Client currency.** Under Client currency, pick another currency, for example USD. A spinner shows, then the total in USD with the rate and its date. With the Final price discount, type the total in USD and check the discount under it.
5. **Save and review.** Save the quote. It appears at the top of the list with a "Quote saved" message. Tap it to see the saved details. Change a service's price in the Services tab and check that the saved quote does not change.
6. **Delete.** Swipe left on a quote and tap Delete. An alert asks first.
7. **Relaunch.** Stop the app in Xcode and run it again. Services, quotes, and all settings are still there.
8. **Failed request and retry.** Turn off the Mac's Wi-Fi, then pick a client currency on a new quote. The sheet shows "Couldn't load today's rate" with a Retry button. Turn Wi-Fi back on and tap Retry. The rate loads. To test the currency list, start the app offline and open the currency picker: it shows a message and Retry.
9. **Light and dark.** In Xcode, use the Environment Overrides button in the debug bar to switch Appearance, and go through the tabs.
10. **Larger text.** In the same Environment Overrides, turn up Dynamic Type to the largest accessibility size, and check that the quote sheet and lists stay readable.

**What I tested.** I built and ran the app on a simulated iPhone after each change and went through the steps above by hand, including the empty states, the failed request with Retry, and a relaunch. I checked light and dark appearance and larger text with Environment Overrides. The SwiftUI previews show realistic sample quotes and every state of the rate request. Limits: I tested only in the simulator, not on a physical iPhone, and there are no automated tests.

## Generative AI use
GenAI helped shape this app. I used **Claude Code** as well as **Claude Chat** with the model **Claude Opus 5.5**. I mostly ran Claude Code in manual mode, so it showed me every file change and command first. For the final documentation I let it apply the edits I asked for and then reviewed the diff. I used it because I am new to Swift and many other concepts which we had to tackle in this project, and I wanted to move in the right pace while still learning how the code works. Claude helped writing code chunks where necessary and fix issues. The app idea, the users and their problem, the user stories, the app icon artwork, and all product and architecture decisions are my own. Claude Code helped me think through the decisions and weigh advantages against disadvantages and teach me things I did not know before. The place Claude had a major impact is setting up the API and connecting it, as well as setting up SwiftData, since this is the first time I use any of those and the first time I ever work with Swift.

Claude has done the following:
- **Code review and setup.** It reviewed README and code against common conventions and gave me a list of findings. I fixed what I saw fit inside the merge request that already touched that file.
- **The quote builder.** I copied `ServicesView` myself and asked Claude Code to adapt it into the Quotes screen. After that, it wrote most of the code for the New Quote sheet, the service picker, the quote detail screen, and the VAT and discount math, based on my instructions and with help from Claude. I then asked it to review all changes and report any piece of code that was unnecessary from the adaptation.
- **Exchange rate API.** This is where Claude had the biggest impact, because it was my first time connecting an app to a web API. It helped me understand how an API works and choose the Frankfurter API (free, no key needed) and wrote `ExchangeRateService` using the lecture notes and my input regarding how it should be built. Along the way it explained each step, so I understand how a request travels from the app to the server and back.
- **Tutor review fixes.** It explained my tutor's comments when I did not understand them, then suggested small fixes that I approved one at a time, and changed the suggestion based on what I saw fitting. It also helped me draft my replies to the tutor.
- **App name and icon.** I designed the icon. Claude Code showed me how to add it and how to change the app's display name to Tally everywhere a user can see it.
- **Swift package.** I wanted a UI element that confirms a user's action. Claude Code suggested packages, I chose PopupView, and it suggested the toast code, which I approved after review.
- **Writing.** It drafted parts of this README, as well as issue descriptions, merge request descriptions, and commit messages. I edited these to match my own wording and decisions.
- **Requirements check.** It compared the app on `main` with the course requirements and listed what was still missing, which I used to plan my last steps.

**How I checked the results.** I read each change before approving it. When I didn't understand a line, I asked for an explanation. I rejected changes that went beyond what I asked for. I built and ran the app in the simulator after each change and tried the affected flows by hand, including the empty states. My tutor reviewed every merge request before I merged it. Each merge request discloses GenAI usage in its description.

## Abbott's Technique

**Nouns**
| Noun in the text | Verdict | Where it lands |
|---|---|---|
| service | class | Service |
| usual services, the list | class | ServiceCatalogue |
| quote | class | Quote |
| a service picked for a song | class | QuoteItem |
| client's currency, exchange rate | class | ClientConversion |
| saved quotes, history | class | QuoteBook |
| rules, deposit, terms, preferred currency | class | UserSettings |
| producer | no class, there is only one user | name, email, and phone on UserSettings |
| client | no class | clientName on Quote, currency on ClientConversion |
| song | no class | projectTitle on Quote |
| total | no class, it is saved with the quote | total on Quote |
| deposit amount | no class, it is a calculation | deposit() on Quote, from total and depositPercent |

**Verbs**
| Verb in the text | Lands in |
|---|---|
| keep, set up the list | addService, editService, deleteService on ServiceCatalogue |
| tap the services | addItem on Quote |
| adjust the amounts | changeItemPrice on Quote |
| remove | removeItem on Quote |
| see the total | total on Quote |
| see it in the client's currency | convert() on ClientConversion |
| save | saveQuote on QuoteBook |
| find later | sortByDate on QuoteBook |

**Adjectives and small facts**
Usual and set price becomes price and name on Service. Included revisions becomes includedRevisions on Service and QuoteItem. Preferred currency becomes preferredCurrency. Client's currency becomes currency on ClientConversion. Today's rate becomes rate and rateDate. Deposit becomes depositPercent. Fair rules becomes terms. Under a client's name becomes clientName and date. The producer's own details become name, businessName, email, phone, address, and taxNumber. All of these are in the UML.
