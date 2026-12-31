# IQS Connect app

The phone app for the ASABE International Quarter Scale competition: live runs and video, results, tractor photos and teams. It shows the same data as [iqsconnect.org](https://iqsconnect.org).

What it should do is in the [app page of the spec](https://github.com/ASABE-IQSN/ASABE_IQS_Mega_Repo/blob/main/docs/spec/components/app.md).

## Run it

With [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer:

```bash
cd iqs_flutter_app
flutter run
```

That uses the real website. To use one on your own computer, give both addresses. On an Android emulator, your computer is `10.0.2.2`.

```bash
flutter run --dart-define=SITE_URL=http://10.0.2.2:8000 --dart-define=LIVE_URL=http://10.0.2.2:8001
```

For a live run without a tractor, use the [Event Simulator](https://github.com/ASABE-IQSN/ASABE_IQS_Event_Simulator) with the website's run control page.

## Check it

```bash
flutter analyze
flutter test
```

Each pull request runs these and builds the app. The Android build can be downloaded from the bottom of the check's page and installed on a phone.

## Where things are

| Folder in `lib/` | What is in it |
|---|---|
| `core/` | Colors, fonts, addresses, how numbers and times are written |
| `data/` | Getting pages from the website, saving them on the phone, the live feed, favorites |
| `live/` | The Live tab. `live_controller.dart` decides when to connect and what is on track |
| `results/`, `tractors/`, `teams/` | The other tabs, and the pages they open |
| `widgets/` | Shared pieces: lists, photos and their viewer, charts, video |

Worth knowing:

- Every page goes through `ApiPage`, which shows the saved copy first, then the new one. That is why there are no loading spinners.
- The live feed only says that something changed. The Live tab then asks for `/api/v1/live/` again, and open results do the same.
- The server sends event times as the time on the clock at the event, marked as UTC. Show them as they are, without converting.
- Nothing may be drawn on top of the YouTube player. That is one of YouTube's rules.
