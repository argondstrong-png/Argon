# Law Cards

Offline law flashcards for Garmin Venu and vívoactive watches (Connect IQ).

Pick a subject, read the question, tap to see the answer, then rate yourself.
Cards you mark **Knew it** drop out of the deck until every card in it is known.
Progress is stored on the watch.

| Input | Question | Answer |
| --- | --- | --- |
| Tap left / right half | Show answer | Again / Knew it |
| Action button | Show answer | Knew it |
| Swipe up / down | Turn page | Turn page |
| Swipe right or back button | Back to subjects | Back to subjects |

**Reset progress** is at the bottom of the subject list.

## Install on your watch

1. Install the [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/),
   sign in with your Garmin account, then download the latest SDK and your watch's
   device files.
2. Install [VS Code](https://code.visualstudio.com/) and Garmin's **Monkey C** extension.
3. Open this folder in VS Code. From the command palette, run
   **Monkey C: Generate a Developer Key** (once), then **Monkey C: Build for Device**
   and choose your watch.
4. Connect the watch by USB and copy the `.prg` file to its `GARMIN/APPS` folder.
   On a Mac you need an MTP app, such as OpenMTP, to see the watch's files.
5. Unplug the watch and open **Law Cards** from its app list.

To try it without a watch, open a source file and press F5 to start the simulator.

## Edit the cards

Each subject is a file in `resources/decks/`. Add an entry with an `id` that is
unique within that file, a question `q` and an answer `a`:

```json
{"id": "cc1156", "q": "Art. 1156: What is an obligation?", "a": "A juridical necessity to give, to do or not to do."}
```

Keep an existing card's `id` when you reword it, or its progress is lost. Rebuild
and copy the app again after editing. To add a subject, see `Decks` in
`source/Deck.mc`.

The answers are condensed, not verbatim. Check them against the codal before
relying on them.
