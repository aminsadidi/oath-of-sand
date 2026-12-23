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

## 6. All prompts

Total: 256 images. Each line in a code block is one complete prompt.


### Phase 0: style check (8 images)

**`final/items/nail_club.png`** (1024x1024)
```text
Game item illustration: a brutal home-made club, heavy wooden head with long bent rusty iron nails driven through it, held together by a rusty iron band, rope grip. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/scutum_t5.png`** (1024x1024)
```text
Game item illustration: a scutum, tall curved rectangular Roman shield with a centre boss. Condition: a gift from the emperor. Black and crimson enamel, gold rim, golden eagle relief around the boss, small garnets; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sandals_t3.png`** (1024x1024)
```text
Game item illustration: a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles. Condition: a good arena piece. Clean dyed red linen and firm new leather, bronze studs, simple woven border. One single object, complete and not cut, three-quarter view, standing side by side, toes to the lower right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/faces/thracian_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Thracian from the Balkans, weathered fair-tan skin. Wide face, high cheekbones, amber eyes, two thick brown braids, tattoo lines on the chin, crooked nose. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Gaul from Celtic France, fair ruddy skin. Broad smile, straight white teeth, sea-blue eyes, golden-red long hair, proud thick moustache, polished torc. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Germanic tribesman from the Rhine, pale skin reddened by wind. Giant with a heavy ridge over the eyes, blond beard down to the chest, side knot of hair above the ear, wide flat nose. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Nubian from the upper Nile, very dark brown skin. Lined noble face, short white hair and white beard, heavy eyelids, three old ritual scars on each cheek. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/brand/icon.png`** (1024x1024)
```text
App icon for a mobile game. Murmillo gladiator helmet facing the viewer, glowing eyes in the dark grille, tall red crest, burning golden sand and sun behind. Strong simple shape that reads at 48 pixels, full-bleed square. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame.
```


### Phase 1: home-made weapons and all tier 1 gear (26 images)

**`final/items/wraps.png`** (1024x1024)
```text
Game item illustration: a pair of rolled dirty linen fist wraps, frayed and stained with dust, tied with thin cord, used for bare-knuckle fights. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, resting one on the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/stick.png`** (1024x1024)
```text
Game item illustration: a plain fighting stick, a thick knotty olive branch with bark still on one end and a worn hand grip. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cudgel.png`** (1024x1024)
```text
Game item illustration: a heavy wooden cudgel, thick knotted root head, cracked and dented, grip wrapped with an old rag. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/stone_hammer.png`** (1024x1024)
```text
Game item illustration: a crude hammer made of a rough river stone tied into a split branch with rawhide strips. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/board.png`** (1024x1024)
```text
Game item illustration: a crude shield made from a broken cart board with a rope handle, one bent iron hinge still on it. Condition: made by a poor man from what was lying around, dirty and used. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gladius_t1.png`** (1024x1024)
```text
Game item illustration: a Roman gladius, short straight wide double-edged sword with a round pommel. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/spatha_t1.png`** (1024x1024)
```text
Game item illustration: a Roman spatha, long slim straight double-edged cavalry sword. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/pugio_t1.png`** (1024x1024)
```text
Game item illustration: a Roman pugio, wide leaf-shaped dagger with a raised centre rib. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/hasta_t1.png`** (1024x1024)
```text
Game item illustration: a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trident_t1.png`** (1024x1024)
```text
Game item illustration: a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/axe_t1.png`** (1024x1024)
```text
Game item illustration: a one-handed war axe with a broad curved single blade. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/mace_t1.png`** (1024x1024)
```text
Game item illustration: a one-handed war mace with a heavy flanged metal head. Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/net_t1.png`** (1024x1024)
```text
Game item illustration: a retiarius throwing net. Condition: the poorest scrap. Old frayed fishing net with torn holes, small stones tied as weights. One single object, complete and not cut, three-quarter view, folded in a loose hanging bundle with the weights visible, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/scutum_t1.png`** (1024x1024)
```text
Game item illustration: a scutum, tall curved rectangular Roman shield with a centre boss. Condition: the poorest scrap. Uneven cracked planks held with rope and bent nails, splintered rim, no paint. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/parma_t1.png`** (1024x1024)
```text
Game item illustration: a parma, small round convex shield with a centre boss. Condition: the poorest scrap. Uneven cracked planks held with rope and bent nails, splintered rim, no paint. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_murmillo_t1.png`** (1024x1024)
```text
Game item illustration: an empty murmillo gladiator helmet with a broad brim, tall crest and a full face grille. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_thraex_t1.png`** (1024x1024)
```text
Game item illustration: an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cuirass_t1.png`** (1024x1024)
```text
Game item illustration: an empty chest armour for a gladiator, breastplate with shoulder straps. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/manica_t1.png`** (1024x1024)
```text
Game item illustration: an empty manica, arm guard of overlapping curved plates from shoulder to wrist. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, slightly bent and diagonal, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/greaves_t1.png`** (1024x1024)
```text
Game item illustration: a pair of empty shin guards for a gladiator. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_open_t1.png`** (1024x1024)
```text
Game item illustration: an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/tunic_t1.png`** (1024x1024)
```text
Game item illustration: an empty short sleeveless gladiator tunic with a wide belt. Condition: the poorest scrap. Coarse undyed sackcloth, stains, torn edges, patches sewn with thick thread. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trousers_t1.png`** (1024x1024)
```text
Game item illustration: empty padded knee-length fighting trousers with leather straps around the thighs. Condition: the poorest scrap. Coarse undyed sackcloth, stains, torn edges, patches sewn with thick thread. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/bracer_t1.png`** (1024x1024)
```text
Game item illustration: a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside. Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gloves_t1.png`** (1024x1024)
```text
Game item illustration: a pair of empty fingerless leather fighting gloves with protected knuckles. Condition: the poorest scrap. Coarse undyed sackcloth, stains, torn edges, patches sewn with thick thread. One single object, complete and not cut, three-quarter view, resting one slightly over the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sandals_t1.png`** (1024x1024)
```text
Game item illustration: a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles. Condition: the poorest scrap. Coarse undyed sackcloth, stains, torn edges, patches sewn with thick thread. One single object, complete and not cut, three-quarter view, standing side by side, toes to the lower right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```


### Phase 2: faces, first half (40 images)

**`final/faces/roman_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Roman from Italy, olive skin. Oval face, soft jaw, large hooked nose, thick straight brows, short black curls, first thin beard, ears that stick out. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Roman from Italy, olive skin. Massive square jaw, small deep-set dark eyes, flat wide nose, shaved head, one cauliflower ear, short black beard. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Roman from Italy, olive skin. Thin triangular face, hollow cheeks, crooked long nose, oily black hair combed back, thin moustache, heavy eyelids. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Roman from Italy, olive skin. Wide cheekbones, brows that meet in the middle, bulging dark eyes, uneven hacked black hair, patchy beard, bitten lower lip. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Roman from Italy, olive skin. Strong straight nose, thick dark brows, brown eyes, dark hair in one tight braid around the head, small scar on the upper lip. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Thracian from the Balkans, weathered fair-tan skin. Long bony face, drooping grey moustache, shaved scalp with a single grey topknot, faded blue tattoo lines on the neck, missing part of one ear. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Thracian from the Balkans, weathered fair-tan skin. Fox-like face, pointed chin, green eyes, long brown topknot with shaved sides, short goatee, tattoo dots under one eye. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Thracian from the Balkans, weathered fair-tan skin. Strong cheekbones, honey-coloured eyes, long wavy chestnut hair, short well-kept beard, single gold earring. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Thracian from the Balkans, weathered fair-tan skin. Heavy brow, calm grey eyes, straight nose, short brown hair, full square beard with a few grey hairs, tattooed snake on the neck. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Thracian from the Balkans, weathered fair-tan skin. Narrow face, pale grey eyes, ash-brown hair shaved on one side, tattooed band across both cheeks, thin mouth. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Gaul from Celtic France, fair ruddy skin. Freckled long face, bright blue eyes, big ears, untidy copper hair, soft red down on the upper lip. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Gaul from Celtic France, fair ruddy skin. Enormous round head, huge red moustache with braided ends, double chin of muscle, small blue eyes, lime-stiffened spiky hair. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Gaul from Celtic France, fair ruddy skin. Long crooked jaw, sly blue-grey eyes, strawberry-blond hair in a loose tail, short ginger beard, scar at the corner of the mouth. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Gaul from Celtic France, fair ruddy skin. Bright red wild mane, blue war paint smeared over half of the face, pale staring eyes, broken nose, short red beard. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Gaul from Celtic France, fair ruddy skin. Freckled strong face, blue eyes, thick copper braid over the shoulder, square chin, small scar on the cheekbone. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Germanic tribesman from the Rhine, pale skin reddened by wind. Weathered face like old wood, one blind milky eye, long grey-blond beard with bone beads, bald crown. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Germanic tribesman from the Rhine, pale skin reddened by wind. Lean face, long nose, light grey eyes, dark blond hair in a tight knot on the side of the head, short stubble. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Germanic tribesman from the Rhine, pale skin reddened by wind. Bright blue eyes, strong jaw, thick golden hair to the shoulders, short golden beard, small scar that only adds charm. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Germanic tribesman from the Rhine, pale skin reddened by wind. Long solemn face, grey eyes, brown-blond hair tied back, neat full beard, vertical scar on the forehead. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Germanic tribesman from the Rhine, pale skin reddened by wind. Sharp face, nearly white hair pulled back, pale lashes, light grey eyes, long scar along the jaw. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Nubian from the upper Nile, very dark brown skin. Smooth round face, big dark eyes, full lips, very short natural hair, no beard, small gap between the front teeth. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Nubian from the upper Nile, very dark brown skin. Colossal neck, shaved head, broad nose, short dense beard, thick lips, thick copper ring in one ear. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Nubian from the upper Nile, very dark brown skin. Oval face, gold-brown narrow eyes, neat goatee, tightly braided rows of hair, small silver nose ring. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Nubian from the upper Nile, very dark brown skin. White clay painted across the eyes, wide open eyes, loose thick locks, scarified dots on the forehead, flared nostrils. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Nubian from the upper Nile, very dark brown skin. Strong wide cheekbones, long tight braids tied high, full lips, copper hoops, small scar through one brow. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Greek from the Aegean islands, sun-bronzed skin. Philosopher-like face, long grey curls and beard, broken straight nose, deep-set brown eyes, scar on the temple. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Greek from the Aegean islands, sun-bronzed skin. Runner's lean face, light brown eyes, short sun-bleached curls, clean-shaven, thin leather band round the head. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Greek from the Aegean islands, sun-bronzed skin. Young-god beauty, golden-brown curls, straight nose in one line with the forehead, clean-shaven, warm brown eyes. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Greek from the Aegean islands, sun-bronzed skin. Square bearded face, combed dark curls, straight nose, steady hazel eyes, deep line between the brows. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Greek from the Aegean islands, sun-bronzed skin. Oval face, heavy eyelids, black wavy hair in a low knot, grey-green eyes, thin scar on the neck. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Syrian from Palmyra, warm brown skin. Slim face, very large dark eyes, thick lashes, joined thin brows, black wavy hair, faint moustache. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Syrian from Palmyra, warm brown skin. Barrel neck, thick black curled beard, shaved upper lip, heavy brows, dark ringed eyes, bald head. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Syrian from Palmyra, warm brown skin. Kohl around narrow black eyes, pointed oiled beard, long oiled black hair, high cheekbones, amused mouth. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Syrian from Palmyra, warm brown skin. Gaunt burning face, black eyes with white visible all round, tangled long black hair, uneven beard, rope scar on the neck. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Syrian from Palmyra, warm brown skin. Strong aquiline nose, thick black brows, kohl-lined eyes, long black wavy hair tied back, small tattoo on the chin. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Briton from Celtic Britain, very pale freckled skin. Craggy face, long tangled grey hair, faded blue swirl tattoos on the cheeks, bushy grey brows, one missing tooth. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Briton from Celtic Britain, very pale freckled skin. Sharp thin face, dark blue eyes, black hair cropped short and uneven, blue woad stripe over the nose, clean chin. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Briton from Celtic Britain, very pale freckled skin. Dark wavy hair, bright grey-blue eyes, dimples, short dark beard, fine blue band painted on the forehead. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Briton from Celtic Britain, very pale freckled skin. Gentle strong face, brown long hair tied back, full brown beard, grey eyes, old axe scar on the collarbone. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Briton from Celtic Britain, very pale freckled skin. Raven-black long hair, white skin, pale blue eyes, blue painted dots below the eyes, narrow chin. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the left, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```


### Phase 3: places and arenas; tier 2 gear (37 images)

**`final/items/gladius_t2.png`** (1024x1024)
```text
Game item illustration: a Roman gladius, short straight wide double-edged sword with a round pommel. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/spatha_t2.png`** (1024x1024)
```text
Game item illustration: a Roman spatha, long slim straight double-edged cavalry sword. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sica_t2.png`** (1024x1024)
```text
Game item illustration: a Thracian sica, short sword with a blade curved forward like a claw. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/pugio_t2.png`** (1024x1024)
```text
Game item illustration: a Roman pugio, wide leaf-shaped dagger with a raised centre rib. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/hasta_t2.png`** (1024x1024)
```text
Game item illustration: a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trident_t2.png`** (1024x1024)
```text
Game item illustration: a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/axe_t2.png`** (1024x1024)
```text
Game item illustration: a one-handed war axe with a broad curved single blade. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/mace_t2.png`** (1024x1024)
```text
Game item illustration: a one-handed war mace with a heavy flanged metal head. Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/net_t2.png`** (1024x1024)
```text
Game item illustration: a retiarius throwing net. Condition: a cheap village-made piece. Rough hemp net, uneven knots, clay weights. One single object, complete and not cut, three-quarter view, folded in a loose hanging bundle with the weights visible, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/scutum_t2.png`** (1024x1024)
```text
Game item illustration: a scutum, tall curved rectangular Roman shield with a centre boss. Condition: a cheap village-made piece. Plain wood covered with patched rawhide, dented iron centre boss, faded single-colour paint. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/parma_t2.png`** (1024x1024)
```text
Game item illustration: a parma, small round convex shield with a centre boss. Condition: a cheap village-made piece. Plain wood covered with patched rawhide, dented iron centre boss, faded single-colour paint. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_murmillo_t2.png`** (1024x1024)
```text
Game item illustration: an empty murmillo gladiator helmet with a broad brim, tall crest and a full face grille. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_thraex_t2.png`** (1024x1024)
```text
Game item illustration: an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cuirass_t2.png`** (1024x1024)
```text
Game item illustration: an empty chest armour for a gladiator, breastplate with shoulder straps. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/manica_t2.png`** (1024x1024)
```text
Game item illustration: an empty manica, arm guard of overlapping curved plates from shoulder to wrist. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, slightly bent and diagonal, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/greaves_t2.png`** (1024x1024)
```text
Game item illustration: a pair of empty shin guards for a gladiator. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_open_t2.png`** (1024x1024)
```text
Game item illustration: an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/tunic_t2.png`** (1024x1024)
```text
Game item illustration: an empty short sleeveless gladiator tunic with a wide belt. Condition: a cheap village-made piece. Plain brown wool and thin leather, simple stitching, one patch. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trousers_t2.png`** (1024x1024)
```text
Game item illustration: empty padded knee-length fighting trousers with leather straps around the thighs. Condition: a cheap village-made piece. Plain brown wool and thin leather, simple stitching, one patch. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/bracer_t2.png`** (1024x1024)
```text
Game item illustration: a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside. Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gloves_t2.png`** (1024x1024)
```text
Game item illustration: a pair of empty fingerless leather fighting gloves with protected knuckles. Condition: a cheap village-made piece. Plain brown wool and thin leather, simple stitching, one patch. One single object, complete and not cut, three-quarter view, resting one slightly over the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sandals_t2.png`** (1024x1024)
```text
Game item illustration: a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles. Condition: a cheap village-made piece. Plain brown wool and thin leather, simple stitching, one patch. One single object, complete and not cut, three-quarter view, standing side by side, toes to the lower right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/places/title.png`** (1080x1920)
```text
Background painting for a phone game screen. A lone gladiator seen small from behind walks through a dark gate into a huge sunlit colosseum, sand in the air, empty bright sky at the top for a logo. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/ludus_1.png`** (1080x1920)
```text
Background painting for a phone game screen. Poor gladiator school: dusty training yard, leaning wooden posts, patched canvas shade, mud-brick walls. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/ludus_2.png`** (1080x1920)
```text
Background painting for a phone game screen. Respectable gladiator school: stone yard with columns, wooden practice posts, weapon racks, clean sand. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/ludus_3.png`** (1080x1920)
```text
Background painting for a phone game screen. Famous gladiator school: marble courtyard, statues of champions, small garden and pool, red banners without symbols. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/market.png`** (1080x1920)
```text
Background painting for a phone game screen. Roman market square where fighters are hired: wooden platform, awnings, hanging lanterns, temple behind. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/shop.png`** (1080x1920)
```text
Background painting for a phone game screen. Inside an arms merchant's stall: shelves and hooks with helmets, shields and blades at the sides, wooden counter, oil lamps. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/infirmary.png`** (1080x1920)
```text
Background painting for a phone game screen. Roman physician's room: stone table, bronze tools, jars of herbs, clean linen, light from a high window. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/barracks.png`** (1080x1920)
```text
Background painting for a phone game screen. Gladiator sleeping quarters: stone cells, straw beds, torchlight, scratched marks on the wall. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/smithy.png`** (1080x1920)
```text
Background painting for a phone game screen. Roman weapon forge at dusk: glowing coals, anvil, hammers, half-finished blades, sparks. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/memorial.png`** (1080x1920)
```text
Background painting for a phone game screen. Quiet marble hall of memory: wooden swords and laurel wreaths on the walls, candles, one beam of light. Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No text, no letters, no frame, no modern objects.
```

**`final/places/arena_5.png`** (1080x1920)
```text
Background painting for a phone game battle screen. Village sand pit with a crooked wooden fence, a few farmers watching, hay and carts. The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No fighters, no text, no letters, no frame.
```

**`final/places/arena_4.png`** (1080x1920)
```text
Background painting for a phone game battle screen. Small-town timber arena with wooden benches, some coloured awnings, a modest crowd. The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No fighters, no text, no letters, no frame.
```

**`final/places/arena_3.png`** (1080x1920)
```text
Background painting for a phone game battle screen. Provincial stone arena, full rows of people, plain arches, red awnings. The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No fighters, no text, no letters, no frame.
```

**`final/places/arena_2.png`** (1080x1920)
```text
Background painting for a phone game battle screen. Large grand arena in Capua, high stone rows, statues, huge cheering crowd, petals in the air. The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No fighters, no text, no letters, no frame.
```

**`final/places/arena_1.png`** (1080x1920)
```text
Background painting for a phone game battle screen. The Colosseum in Rome, enormous full stands, marble imperial box, giant awnings, golden dust. The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No fighters, no text, no letters, no frame.
```


### Phase 4: people, shop icons, buildings; tier 3 gear (42 images)

**`final/items/gladius_t3.png`** (1024x1024)
```text
Game item illustration: a Roman gladius, short straight wide double-edged sword with a round pommel. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/spatha_t3.png`** (1024x1024)
```text
Game item illustration: a Roman spatha, long slim straight double-edged cavalry sword. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sica_t3.png`** (1024x1024)
```text
Game item illustration: a Thracian sica, short sword with a blade curved forward like a claw. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/pugio_t3.png`** (1024x1024)
```text
Game item illustration: a Roman pugio, wide leaf-shaped dagger with a raised centre rib. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/hasta_t3.png`** (1024x1024)
```text
Game item illustration: a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trident_t3.png`** (1024x1024)
```text
Game item illustration: a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/axe_t3.png`** (1024x1024)
```text
Game item illustration: a one-handed war axe with a broad curved single blade. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/mace_t3.png`** (1024x1024)
```text
Game item illustration: a one-handed war mace with a heavy flanged metal head. Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/net_t3.png`** (1024x1024)
```text
Game item illustration: a retiarius throwing net. Condition: a good arena piece. Strong tight hemp net, neat knots, lead weights. One single object, complete and not cut, three-quarter view, folded in a loose hanging bundle with the weights visible, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/scutum_t3.png`** (1024x1024)
```text
Game item illustration: a scutum, tall curved rectangular Roman shield with a centre boss. Condition: a good soldier's piece. Smooth painted red leather face, clean bronze rim and boss, simple yellow wing pattern. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/parma_t3.png`** (1024x1024)
```text
Game item illustration: a parma, small round convex shield with a centre boss. Condition: a good soldier's piece. Smooth painted red leather face, clean bronze rim and boss, simple yellow wing pattern. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_murmillo_t3.png`** (1024x1024)
```text
Game item illustration: an empty murmillo gladiator helmet with a broad brim, tall crest and a full face grille. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_thraex_t3.png`** (1024x1024)
```text
Game item illustration: an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cuirass_t3.png`** (1024x1024)
```text
Game item illustration: an empty chest armour for a gladiator, breastplate with shoulder straps. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/manica_t3.png`** (1024x1024)
```text
Game item illustration: an empty manica, arm guard of overlapping curved plates from shoulder to wrist. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, slightly bent and diagonal, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/greaves_t3.png`** (1024x1024)
```text
Game item illustration: a pair of empty shin guards for a gladiator. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_open_t3.png`** (1024x1024)
```text
Game item illustration: an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/tunic_t3.png`** (1024x1024)
```text
Game item illustration: an empty short sleeveless gladiator tunic with a wide belt. Condition: a good arena piece. Clean dyed red linen and firm new leather, bronze studs, simple woven border. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trousers_t3.png`** (1024x1024)
```text
Game item illustration: empty padded knee-length fighting trousers with leather straps around the thighs. Condition: a good arena piece. Clean dyed red linen and firm new leather, bronze studs, simple woven border. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/bracer_t3.png`** (1024x1024)
```text
Game item illustration: a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside. Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gloves_t3.png`** (1024x1024)
```text
Game item illustration: a pair of empty fingerless leather fighting gloves with protected knuckles. Condition: a good arena piece. Clean dyed red linen and firm new leather, bronze studs, simple woven border. One single object, complete and not cut, three-quarter view, resting one slightly over the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/people/merchant.png`** (1024x1536)
```text
Character portrait for game dialogue. Smiling arms dealer of about 50, round belly, rings, rich striped robe, clever eyes, short grey beard. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/physician.png`** (1024x1536)
```text
Character portrait for game dialogue. Greek doctor of about 60, kind tired face, white beard, simple blue tunic, leather tool roll on the shoulder. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/scout.png`** (1024x1536)
```text
Character portrait for game dialogue. Shrewd talent scout, woman of about 40, travel cloak, sun-dark skin, wax tablet in hand, sharp smile. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/senator.png`** (1024x1536)
```text
Character portrait for game dialogue. Elegant and dangerous senator of about 55, silver hair, white toga with a purple stripe, cold polite smile. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/announcer.png`** (1024x1536)
```text
Character portrait for game dialogue. Arena announcer of about 35, mid-shout, arms open, bright red and gold costume, joyful face. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/rival.png`** (1024x1536)
```text
Character portrait for game dialogue. Arrogant rival school owner of about 38, oiled black curls, expensive dark tunic, gold chain, mocking look. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/people/trainer.png`** (1024x1536)
```text
Character portrait for game dialogue. Old head trainer of about 58, one eye covered with a leather patch, bald, grey beard, wooden practice sword on the shoulder. From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. One person, clearly adult, no text, no frame, not a known actor.
```

**`final/ui/coin.png`** (1024x1024)
```text
Game icon illustration: one thick Roman gold coin with an engraved gladiator helmet, no letters. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gem.png`** (1024x1024)
```text
Game icon illustration: one large cut red garnet with bright inner light in a thin gold setting. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gems_1.png`** (1024x1024)
```text
Game icon illustration: three small cut red garnets. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gems_2.png`** (1024x1024)
```text
Game icon illustration: a small leather pouch, open, full of red garnets. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gems_3.png`** (1024x1024)
```text
Game icon illustration: a bronze bowl heaped with red garnets. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gems_4.png`** (1024x1024)
```text
Game icon illustration: an iron-bound wooden chest, open, full of glowing red garnets. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gems_5.png`** (1024x1024)
```text
Game icon illustration: a huge golden imperial chest with lion feet, overflowing with glowing red garnets. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/ui/gift.png`** (1024x1024)
```text
Game icon illustration: a small wooden crate tied with a red ribbon and a wax seal without letters. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/yard.png`** (1024x1024)
```text
Game icon illustration: a miniature gladiator training yard, round sand floor, wooden posts and weapon rack, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/infirmary.png`** (1024x1024)
```text
Game icon illustration: a miniature Roman clinic building, white walls, red tile roof, jars of herbs by the door, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/barracks.png`** (1024x1024)
```text
Game icon illustration: a miniature stone barracks with small windows and heavy door, red tile roof, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/kitchen.png`** (1024x1024)
```text
Game icon illustration: a miniature Roman kitchen house with smoking dome oven, amphorae and bread, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/smithy.png`** (1024x1024)
```text
Game icon illustration: a miniature open forge with glowing coals, anvil and chimney, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/buildings/stands.png`** (1024x1024)
```text
Game icon illustration: a miniature piece of wooden arena stands with red awning, seen from above at an angle. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```


### Phase 5: faces, second half (36 images)

**`final/faces/roman_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Roman from Italy, olive skin. Square face, deep forehead lines, broken nose, grey cropped hair receding at the temples, grey stubble, long old scar through the left brow. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Roman from Italy, olive skin. Narrow face, long straight nose, dark brown eyes, short messy brown hair pushed forward, clean-shaven, small scar on the chin. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Roman from Italy, olive skin. Classical statue features, straight nose, full lips, perfect brown curls falling on the forehead, clean-shaven, dimple in the chin. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Roman from Italy, olive skin. Long rectangular face, high forehead, hazel eyes, neat grey-brown Caesar haircut, clean-shaven, burn mark on the left cheek. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/roman_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Roman from Italy, olive skin. Long pale face, thin lips, very dark hair cut at the jaw, sharp chin, mole under the right eye. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Thracian from the Balkans, weathered fair-tan skin. Round boyish face, light brown eyes, snub nose, straw-brown bowl of hair, a few freckles, no beard. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Thracian from the Balkans, weathered fair-tan skin. Bull-like head, tiny grey eyes, thick red-brown beard divided in two knots, shaved head, tattooed bands on the shoulders. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Thracian from the Balkans, weathered fair-tan skin. Narrow eyes of different colours, one brown and one grey, sharp nose, shoulder-length brown hair, short trimmed beard. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/thracian_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Thracian from the Balkans, weathered fair-tan skin. Wild brown hair in greasy ropes, broken teeth, spiral tattoos on the forehead, wide nostrils, scar across the nose. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Gaul from Celtic France, fair ruddy skin. Red-nosed broad face, long drooping white-ginger moustache, thinning ginger hair tied back, deep crow's feet, bronze torc at the neck. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Gaul from Celtic France, fair ruddy skin. Slim face, turned-up nose, light green eyes, blond hair spiked back with lime, clean chin, thin blond moustache. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Gaul from Celtic France, fair ruddy skin. Strong square face, deep blue eyes, long ginger-brown hair with two thin braids at the temples, full moustache, clean chin. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/gaul_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Gaul from Celtic France, fair ruddy skin. Slender face, icy green eyes, long straight dark red hair, high forehead, thin faded blue painted line down the face. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Germanic tribesman from the Rhine, pale skin reddened by wind. Pink-cheeked wide face, pale blue eyes, white-blond short hair, almost invisible brows, wispy blond beard. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Germanic tribesman from the Rhine, pale skin reddened by wind. Sunken cheeks, pale green eyes, thin ash-blond hair to the jaw, sparse beard, a nose bent to the left. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Germanic tribesman from the Rhine, pale skin reddened by wind. Shaved sides and matted blond crest, bloodshot blue eyes, black soot around the eyes, bared teeth, forked beard. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/german_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Germanic tribesman from the Rhine, pale skin reddened by wind. Broad shoulders, round strong face, steel-blue eyes, two long blond braids, wind-burned cheeks, broken nose. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Nubian from the upper Nile, very dark brown skin. Slim long face, high cheekbones, almond eyes, short twisted locks on top with shaved sides, clean chin. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Nubian from the upper Nile, very dark brown skin. Perfect symmetrical bones, bright white smile, short shaped hair, thin trimmed beard, gold ear cuffs. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Nubian from the upper Nile, very dark brown skin. Tall forehead, straight noble nose, calm black eyes, close-cropped hair with grey at the temples, short square beard. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/nubian_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Nubian from the upper Nile, very dark brown skin. Very long elegant neck, shaved head, sharp cheekbones, narrow dark eyes, thin line of dotted scars above the brows. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Greek from the Aegean islands, sun-bronzed skin. Curly dark brown hair, long lashes, straight nose, soft first beard, sunburned nose. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Greek from the Aegean islands, sun-bronzed skin. Wrestler's face, crushed ears, thick neck, short dark curls, curly black beard, nose broken twice. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Greek from the Aegean islands, sun-bronzed skin. Long clever face, arched brows, thin curled beard without moustache, green-brown eyes, bald front with curls behind. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Greek from the Aegean islands, sun-bronzed skin. Dark tangled curls, wild black beard, wide amber eyes, old burn on the neck, one chipped tooth. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/greek_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Greek from the Aegean islands, sun-bronzed skin. Straight nose, dark curls tied up with a leather cord, brown eyes, strong jaw, sun freckles on the nose. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_veteran.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 45, survivor of many fights, thick scarred body, Syrian from Palmyra, warm brown skin. Hawk nose, silver-black beard, wrinkled desert skin, black eyes, a grey head wrap loose on the shoulders, scar on the lip. Mood: tired, calm and dangerous, has seen everything. Wearing a worn leather strap across a bare chest. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_swift.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 25, wiry, light and quick, sharp cheekbones, Syrian from Palmyra, warm brown skin. Narrow face, long curved nose, bright brown eyes, short black hair, thin line beard, small earring. Mood: alert and playful, about to move. Wearing a thin sleeveless tunic tied with cord. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_showman.png`** (1024x1024)
```text
Character portrait of one gladiator, very handsome man of about 28, the favourite of the crowd, athletic, Syrian from Palmyra, warm brown skin. Elegant face, long lashes, full styled black beard, wavy shoulder-length hair, honey eyes, gold ring in the ear. Mood: proud smile, chin up, enjoying the attention. Wearing a crimson cloak held by a bronze brooch over a bare shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_stoic.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 36, disciplined former soldier with upright posture, Syrian from Palmyra, warm brown skin. Archer's calm face, deep-set dark eyes, eagle nose, short black beard with grey stripes, neat short hair. Mood: quiet, honourable, unshakable. Wearing a plain leather chest band over a clean dark tunic. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/syrian_shadow.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 33, lean and silent fighter, Syrian from Palmyra, warm brown skin. Slim brown face, hazel eyes, long black braid, thin arched brows, scar from the ear to the cheek. Mood: cold, patient, impossible to read. Wearing a dark high-necked tunic and a loose scarf. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_rookie.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 22, new to the arena, lean, Briton from Celtic Britain, very pale freckled skin. Very freckled narrow face, watery blue eyes, short rusty hair, pointed nose, no beard. Mood: nervous but determined, trying not to show fear. Wearing a rough undyed linen tunic with a torn neckline. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_brute.png`** (1024x1024)
```text
Character portrait of one gladiator, huge man of about 32, giant neck and trapezius muscles, heavy bones, Briton from Celtic Britain, very pale freckled skin. Bear-like man, wild dark-red beard, long unkempt hair, blue tattoo over the shoulders, small green eyes. Mood: slow burning threat, looking down at the viewer. Wearing a bare chest with a wide studded leather harness. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_cunning.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 34, clever survivor with narrow watchful eyes, Briton from Celtic Britain, very pale freckled skin. Pale long face, crafty light green eyes, long nose, brown hair to the shoulders, thin beard, blue painted swirl on the temple. Mood: half smile, one eyebrow slightly raised, hiding a plan. Wearing a dark hooded cloak pushed back on the shoulders. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_fury.png`** (1024x1024)
```text
Character portrait of one gladiator, man of about 30, wild and bloodthirsty fighter, veins on the neck, Briton from Celtic Britain, very pale freckled skin. Whole face painted with blue woad, only eyes and teeth bright, hair stiff and spiked, heavy scarred brow. Mood: barely controlled rage, clenched teeth, burning stare. Wearing a bare chest with a rough fur strip on one shoulder. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```

**`final/faces/briton_lioness.png`** (1024x1024)
```text
Character portrait of one gladiator, woman of about 28, strong arena fighter with athletic shoulders, Briton from Celtic Britain, very pale freckled skin. Mane of curly red hair, freckles, green eyes, blue woad spirals on one cheek, strong jaw. Mood: fierce and fearless, direct stare. Wearing a high-necked linen tunic under a leather shoulder guard. Framing: head, neck and upper chest, square, head turned slightly to the right, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.
```


### Phase 6: events, emblems, trophies; tier 4 gear (46 images)

**`final/items/gladius_t4.png`** (1024x1024)
```text
Game item illustration: a Roman gladius, short straight wide double-edged sword with a round pommel. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/spatha_t4.png`** (1024x1024)
```text
Game item illustration: a Roman spatha, long slim straight double-edged cavalry sword. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sica_t4.png`** (1024x1024)
```text
Game item illustration: a Thracian sica, short sword with a blade curved forward like a claw. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/pugio_t4.png`** (1024x1024)
```text
Game item illustration: a Roman pugio, wide leaf-shaped dagger with a raised centre rib. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/hasta_t4.png`** (1024x1024)
```text
Game item illustration: a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trident_t4.png`** (1024x1024)
```text
Game item illustration: a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/axe_t4.png`** (1024x1024)
```text
Game item illustration: a one-handed war axe with a broad curved single blade. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/mace_t4.png`** (1024x1024)
```text
Game item illustration: a one-handed war mace with a heavy flanged metal head. Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/net_t4.png`** (1024x1024)
```text
Game item illustration: a retiarius throwing net. Condition: a master's work. Dark red waxed cord, bronze weights shaped like small shells. One single object, complete and not cut, three-quarter view, folded in a loose hanging bundle with the weights visible, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/scutum_t4.png`** (1024x1024)
```text
Game item illustration: a scutum, tall curved rectangular Roman shield with a centre boss. Condition: a master's work. Deep red lacquer, wide polished bronze rim, boss shaped as a lion head, embossed laurel wreaths. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/parma_t4.png`** (1024x1024)
```text
Game item illustration: a parma, small round convex shield with a centre boss. Condition: a master's work. Deep red lacquer, wide polished bronze rim, boss shaped as a lion head, embossed laurel wreaths. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_thraex_t4.png`** (1024x1024)
```text
Game item illustration: an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cuirass_t4.png`** (1024x1024)
```text
Game item illustration: an empty chest armour for a gladiator, breastplate with shoulder straps. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/manica_t4.png`** (1024x1024)
```text
Game item illustration: an empty manica, arm guard of overlapping curved plates from shoulder to wrist. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, slightly bent and diagonal, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/greaves_t4.png`** (1024x1024)
```text
Game item illustration: a pair of empty shin guards for a gladiator. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_open_t4.png`** (1024x1024)
```text
Game item illustration: an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/tunic_t4.png`** (1024x1024)
```text
Game item illustration: an empty short sleeveless gladiator tunic with a wide belt. Condition: a master's work. Fine crimson wool and padded dark leather, polished bronze plates, embroidered laurel border. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trousers_t4.png`** (1024x1024)
```text
Game item illustration: empty padded knee-length fighting trousers with leather straps around the thighs. Condition: a master's work. Fine crimson wool and padded dark leather, polished bronze plates, embroidered laurel border. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/bracer_t4.png`** (1024x1024)
```text
Game item illustration: a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside. Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gloves_t4.png`** (1024x1024)
```text
Game item illustration: a pair of empty fingerless leather fighting gloves with protected knuckles. Condition: a master's work. Fine crimson wool and padded dark leather, polished bronze plates, embroidered laurel border. One single object, complete and not cut, three-quarter view, resting one slightly over the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sandals_t4.png`** (1024x1024)
```text
Game item illustration: a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles. Condition: a master's work. Fine crimson wool and padded dark leather, polished bronze plates, embroidered laurel border. One single object, complete and not cut, three-quarter view, standing side by side, toes to the lower right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/events/feast.png`** (1920x1080)
```text
Wide story illustration for a game event. Victory feast at night in a school yard, long table, laughing gladiators, lamps, roast meat. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/escape.png`** (1920x1080)
```text
Wide story illustration for a game event. Two gladiators climb the school wall by rope at night, moonlight, a guard's torch in the distance. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/bribe.png`** (1920x1080)
```text
Wide story illustration for a game event. A purse of coins slides over a dark table from a gloved hand to a hesitating man, candlelight. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/omen.png`** (1920x1080)
```text
Wide story illustration for a game event. An old augur points at a flock of black birds over the arena, worried fighters watch. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/brothers.png`** (1920x1080)
```text
Wide story illustration for a game event. Two scarred fighters clasp forearms before the arena gate, light behind them. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/freedom.png`** (1920x1080)
```text
Wide story illustration for a game event. A gladiator on one knee receives a wooden sword in the sunlit arena, crowd throws petals. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/champion.png`** (1920x1080)
```text
Wide story illustration for a game event. A school owner lifts a golden laurel wreath with three gladiators around, cheering crowd, golden light. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/events/mourning.png`** (1920x1080)
```text
Wide story illustration for a game event. Fighters stand silent around a wooden sword and a wreath lying on the sand at sunset. Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame.
```

**`final/emblems/lion.png`** (1024x1024)
```text
Game icon illustration: roaring lion head. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/wolf.png`** (1024x1024)
```text
Game icon illustration: howling wolf head. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/eagle.png`** (1024x1024)
```text
Game icon illustration: eagle with spread wings. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/bull.png`** (1024x1024)
```text
Game icon illustration: charging bull. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/boar.png`** (1024x1024)
```text
Game icon illustration: wild boar with big tusks. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/snake.png`** (1024x1024)
```text
Game icon illustration: coiled snake ready to strike. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/scorpion.png`** (1024x1024)
```text
Game icon illustration: scorpion seen from above. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/bear.png`** (1024x1024)
```text
Game icon illustration: standing bear. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/horse.png`** (1024x1024)
```text
Game icon illustration: rearing horse. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/raven.png`** (1024x1024)
```text
Game icon illustration: raven on a spear. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/trident.png`** (1024x1024)
```text
Game icon illustration: trident between two dolphins. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/emblems/swords.png`** (1024x1024)
```text
Game icon illustration: two crossed gladius swords over a laurel wreath. Round bronze medallion relief for a gladiator school, dark red enamel field, front view. One single object or group, centred, flat front view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/trophies/cup_5.png`** (1024x1024)
```text
Game icon illustration: a simple clay cup with a rope handle and a small dry wreath, prize of a village sand pit. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/trophies/cup_4.png`** (1024x1024)
```text
Game icon illustration: a dented copper cup with a laurel branch, prize of a town league. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/trophies/cup_3.png`** (1024x1024)
```text
Game icon illustration: a clean bronze cup with two handles and an engraved gladiator. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/trophies/cup_2.png`** (1024x1024)
```text
Game icon illustration: a tall silver cup with lion handles and gold details. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```

**`final/trophies/cup_1.png`** (1024x1024)
```text
Game icon illustration: a magnificent golden imperial cup with an eagle, garnets and a golden laurel wreath. One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame.
```


### Phase 7: tier 5 gear (21 images)

**`final/items/gladius_t5.png`** (1024x1024)
```text
Game item illustration: a Roman gladius, short straight wide double-edged sword with a round pommel. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/spatha_t5.png`** (1024x1024)
```text
Game item illustration: a Roman spatha, long slim straight double-edged cavalry sword. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sica_t5.png`** (1024x1024)
```text
Game item illustration: a Thracian sica, short sword with a blade curved forward like a claw. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/pugio_t5.png`** (1024x1024)
```text
Game item illustration: a Roman pugio, wide leaf-shaped dagger with a raised centre rib. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/hasta_t5.png`** (1024x1024)
```text
Game item illustration: a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trident_t5.png`** (1024x1024)
```text
Game item illustration: a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/axe_t5.png`** (1024x1024)
```text
Game item illustration: a one-handed war axe with a broad curved single blade. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/mace_t5.png`** (1024x1024)
```text
Game item illustration: a one-handed war mace with a heavy flanged metal head. Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon. One single object, complete and not cut, three-quarter view, lying diagonally with the handle at the bottom left and the striking end at the top right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/net_t5.png`** (1024x1024)
```text
Game item illustration: a retiarius throwing net. Condition: a gift from the emperor. Black silk cord woven with gold thread, golden dolphin-shaped weights. One single object, complete and not cut, three-quarter view, folded in a loose hanging bundle with the weights visible, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/parma_t5.png`** (1024x1024)
```text
Game item illustration: a parma, small round convex shield with a centre boss. Condition: a gift from the emperor. Black and crimson enamel, gold rim, golden eagle relief around the boss, small garnets; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_murmillo_t5.png`** (1024x1024)
```text
Game item illustration: an empty murmillo gladiator helmet with a broad brim, tall crest and a full face grille. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_thraex_t5.png`** (1024x1024)
```text
Game item illustration: an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/cuirass_t5.png`** (1024x1024)
```text
Game item illustration: an empty chest armour for a gladiator, breastplate with shoulder straps. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, standing upright and turned slightly to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/manica_t5.png`** (1024x1024)
```text
Game item illustration: an empty manica, arm guard of overlapping curved plates from shoulder to wrist. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, slightly bent and diagonal, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/greaves_t5.png`** (1024x1024)
```text
Game item illustration: a pair of empty shin guards for a gladiator. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/helmet_open_t5.png`** (1024x1024)
```text
Game item illustration: an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, facing three-quarters to the right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/tunic_t5.png`** (1024x1024)
```text
Game item illustration: an empty short sleeveless gladiator tunic with a wide belt. Condition: a gift from the emperor. Black and purple silk with gold thread, soft dark leather, gold lion fittings, small garnets; luxurious but still made for fighting. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/trousers_t5.png`** (1024x1024)
```text
Game item illustration: empty padded knee-length fighting trousers with leather straps around the thighs. Condition: a gift from the emperor. Black and purple silk with gold thread, soft dark leather, gold lion fittings, small garnets; luxurious but still made for fighting. One single object, complete and not cut, three-quarter view, shown from the front as if worn by an invisible person, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/bracer_t5.png`** (1024x1024)
```text
Game item illustration: a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside. Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready. One single object, complete and not cut, three-quarter view, standing side by side, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/gloves_t5.png`** (1024x1024)
```text
Game item illustration: a pair of empty fingerless leather fighting gloves with protected knuckles. Condition: a gift from the emperor. Black and purple silk with gold thread, soft dark leather, gold lion fittings, small garnets; luxurious but still made for fighting. One single object, complete and not cut, three-quarter view, resting one slightly over the other, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```

**`final/items/sandals_t5.png`** (1024x1024)
```text
Game item illustration: a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles. Condition: a gift from the emperor. Black and purple silk with gold thread, soft dark leather, gold lion fittings, small garnets; luxurious but still made for fighting. One single object, complete and not cut, three-quarter view, standing side by side, toes to the lower right, filling about 80 percent of the square, readable at small size. Studio light from the upper left, clear highlights and dark accents. semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.
```
