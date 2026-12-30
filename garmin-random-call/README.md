# Random Call

A Garmin watch app that calls on you like a professor, for Venu and vívoactive
watches (Connect IQ). At random times it asks to open a question. You answer from
memory, then mark yourself, and spaced repetition decides when the card returns.

Each card goes through four screens: the facts, the first letters of the legal
basis, the full line, then the scope trap.

| Input | Result |
| --- | --- |
| Tap | Next page or next step |
| Tap left / right half on the last step | Missed / Got it |
| Action button | Next step, and Got it on the last step |
| Swipe up / down | Turn page |
| Swipe right or back button | Leave |

The menu has **Call me now**, **Weak spots** (cards you last missed) and
**Settings**.

## When cards return

A missed card returns tomorrow. A new card you get right returns in 3 days, then
7, 14 and 30 days. After a miss, the steps start again. Practising a card before
it is due does not move it forward.

## When calls happen

The defaults are 5 calls a day from 7:00 AM to 10:00 PM, none during class (5:30
to 8:30 PM, Monday to Friday) and none on Saturday. All of these can be changed
in **Settings** on the watch. There are also no calls in Do Not Disturb or when
no card is due.

The subject with class that day comes first, then the rest of the term's
subjects, then finished subjects that are due for review:

| Term | Mon | Tue | Wed | Thu | Fri | Sat |
| --- | --- | --- | --- | --- | --- | --- |
| 1, until Feb 27, 2027 | Commercial | Succession | Commercial | Succession | Commercial | |
| 2, Mar 1 to Apr 9 | | Taxation | Evidence | Taxation | Evidence | Evidence |
| 3, from Apr 12 | Property | Admin | Property | Admin | Property | |

The calls switch to the next term the day after the previous one ends. The
schedule is tentative; if it changes, edit `source/Subjects.mc`. If you turn the
Saturday rest day off, calls still skip the Evidence class hours (1:30 to 4:30
PM), which are set in `source/Schedule.mc`.

## Install on your watch

You need a computer for this.

1. Install the [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/),
   sign in with your Garmin account, then download the latest SDK and your watch's
   device files.
2. Install [VS Code](https://code.visualstudio.com/) and Garmin's **Monkey C** extension.
3. Open this folder in VS Code. From the command palette, run
   **Monkey C: Generate a Developer Key** (once), then **Monkey C: Build for Device**
   and choose your watch.
4. Connect the watch by USB and copy the `.prg` file to its `GARMIN/APPS` folder.
   On a Mac you need an MTP app, such as OpenMTP, to see the watch's files.
5. Unplug the watch and open **Random Call** once. That starts the calls.

To try it without a watch, open a source file and press F5 to start the simulator.

## Edit the cards

Each subject is a file in `resources/decks/`. A subject with an empty list is
skipped. Each card has these fields:

| Field | Meaning |
| --- | --- |
| `id` | Unique within the file. Keep it when you reword a card, or its progress is lost. |
| `k` | Short label, such as `Art. 810` |
| `f` | The facts, ending in a question |
| `l` | The full legal basis line. The first letters are made from it. |
| `t` | The scope trap |

Rebuild and copy the app again after editing.

The five cards included are samples written from memory. Check them against the
codal, or replace them, before relying on them.

## Not tested yet

The app compiles, but it has not been run in Garmin's simulator or on a watch.
