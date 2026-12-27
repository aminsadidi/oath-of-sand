"""Which phones are played on GitHub (.github/workflows/phone.yml). phone_matrix.py <how many> <first number>: one line of JSON.
Every Android from 7 up, every kind of screen, and the settings people really use, spread evenly."""
import json, sys

ANDROID = ["24;google_apis", "25;google_apis", "26;google_apis", "28;google_apis", "29;google_apis", "30;google_apis", "31;google_apis", "32;google_apis",
           "33;google_apis", "34;google_apis", "35;google_apis", "36;google_apis", "37.0;google_apis",
           "35;google_apis_ps16k", "36;google_apis_ps16k", "37.0;google_apis_ps16k"]          # the last three: memory pages of 16 KB
SCREEN = [("small", "720x1280", 320), ("cheap", "720x1600", 280), ("fullhd", "1080x1920", 420), ("tall", "1080x2400", 420), ("xperia", "1080x2520", 420), ("old", "480x854", 240),
          ("tablet", "1200x1600", 240), ("quad", "1440x3120", 560), ("fold", "1768x2208", 420), ("tablet10", "1600x2560", 320), ("punch", "1080x2340", 440)]
RAM = [1536, 2048, 3072, 4096]
STORY = ["killer", "full", "turn", "poor", "names", "long", "old"]       # from the sixtieth phone on, see phone_play.py
REPAIR = ["window", "flip", "window", "flip", "turn", "window", "poor", "flip", "killer", "old"]      # from phone 220 on: what was repaired in 0.10.4
LOCALE = ["en-US", "fa-IR", "ar-EG", "fa-IR"]


def phones(many, first):
    for i in range(first, first + many):
        story = "days" if i < 60 else STORY[i % len(STORY)] if i < 220 else REPAIR[i % len(REPAIR)] if i < 240 else 'window'
        name, size, density = SCREEN[i % len(SCREEN)]
        api, image = ANDROID[i % len(ANDROID)].split(";")
        if api == "37.0" and i >= 80:        # its emulator cannot draw on GitHub yet and falls by itself; two are enough to see when it can
            api = "36"
        extra = {}
        if 260 <= i < 300:                   # paying, at the shop that stands in for Myket; the last ones play the 32-bit game (tools/fakeshop)
            story, name, size, density = "shop", "small", "720x1280", 320
            extra = {"build": "shop"}
            if i >= 296:
                story, api, image = ["days", "full"][i % 2], "30", "google_apis"
                extra = {"build": "arm32", "image": "system-images;android-30;google_apis;x86", "ram": 3072}
        if 300 <= i < 340:                   # backup, reminder and the card of a hero, on every Android
            story, name, size, density = "keep", "small", "720x1280", 320
            api, image = ANDROID[(i - 300) % 12].split(";")
            extra = {"locale": "en-US", "ram": max(RAM[i % 4], 3072 if int(api) >= 34 else 2048)}      # the robot reads the windows of the phone
        elif i >= 340:                       # weeks and months on weak phones
            story = "season"
            name, size, density = SCREEN[[0, 1, 5, 2][i % 4]]
            api, image = ANDROID[[1, 3, 5, 8, 10, 4][i % 6]].split(";")
        yield {"id": f"{i:03d}-a{api}{'-16k' if '16k' in image else ''}-{name}{'' if i < 60 else '-' + story}", "image": f"system-images;android-{api};{image};x86_64", "size": size, "density": density,
               "ram": max(RAM[i % len(RAM)], 2048 if float(api) >= 31 else 0, 3072 if float(api) >= 35 else 0),
               "build": "debug" if i % 3 else "release", "seed": i, "locale": LOCALE[(i // 2) % 4], "font": [1.0, 1.3, 1.0, 0.85, 1.5][i % 5], "dark": i % 2, "gpu": "swiftshader_indirect" if api == "37.0" else "swangle_indirect", "nav": ["gestural", "threebutton"][(i // 3) % 2],
               "story": story, "cores": 2 if story == "season" else 4, **extra}


print(json.dumps({"include": list(phones(int(sys.argv[1]), int(sys.argv[2])))}))
