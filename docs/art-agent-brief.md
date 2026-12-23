# Oath of Sand: complete art order

## 1. Mission

You are producing **all art** for **Oath of Sand**, a gladiator-school management game for phones (portrait screen), set in ancient Rome around 80 AD. The player owns a school, hires gladiators who arrive with nothing at all, fights first with bare fists, then with a stick, a cudgel and a nailed club, and slowly buys better weapons, shields, helmets, clothes, gloves, wrist guards, trousers and sandals.

Quality bar: top-tier commercial mobile game. Every image must look like it belongs to the same game.

Work through the phases in section 6 **in order, without skipping**. After phase 0 show the owner the images and go on with phase 1 unless the owner asks for changes. After every phase, report which files are finished.

## 2. How to work

1. Take the next prompt from section 6. Use it exactly as written; the prompt is complete. One image per prompt: no grids, no sheets.
2. **Style references.** The owner has two approved images: the red-crested murmillo helmet (`items/helmet_murmillo_t4`) and the rusty curved sword (`items/sica_t1`). Whenever the image model accepts references, pass both, for style only (line, brushwork, light). Do not make them again: copy them to `final/items/` under those names.
3. Make 2 variants when your quota allows, keep both in `candidates/`, put the better one in `final/`.
4. The five tiers (`_t1` to `_t5`) of one item type must be clearly the same type, each more impressive than the last. Pass the finished lower tier as a reference for the shape.
5. Every face is a different person. After each batch put the faces side by side; if two could be brothers, remake one. Same distance, same light and same background for all of them. Pass an approved face for style only, never for the features.

## 3. Never

Text, letters, numbers, logos, watermarks, frames, UI, modern objects, medieval or fantasy armour, anime, plastic 3D look, pixel art, gore, nudity, a known actor, or art copied from another game. All people are clearly adults (22 or older).

## 4. Delivery (exact; the importer depends on it)

One Google Drive folder named exactly `oath-of-sand-art`. No zip files. PNG, 8-bit, sRGB.

```
oath-of-sand-art/
  manifest.csv         file,phase,model,prompt,seed,notes
  candidates/          <name>_v01.png, _v02.png, ...
  final/faces/  final/items/  final/places/  final/people/  final/events/
  final/ui/  final/buildings/  final/emblems/  final/trophies/  final/brand/
```

- File names exactly as in section 6. `final/` holds one chosen image per name.
- Exact size as given. If the model outputs another size, upscale well, then crop. Never stretch.
- Items, icons, buildings, emblems and trophies stand on perfectly flat pure green `#00FF00`: no shadow, glow or gradient on it.
- Use only a model whose licence allows **commercial use**, and write its exact name in `manifest.csv`.

## 5. Check before moving a file to `final/`

Right size and name; no text; correct eyes and hands; object complete and not cut; background clean; same style as the two references; readable at 120 px wide. If anything fails, make it again.

<!-- prompts -->
