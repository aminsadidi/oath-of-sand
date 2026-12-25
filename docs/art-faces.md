# Oath of Sand: the crowd of faces (3155 different people)

You are an autonomous image agent. Your one job: paint as many gladiator portraits as your allowance permits, one after the other, and put them into Google Drive. The owner is away. Do not ask questions, do not show samples, do not wait for approval, do not stop because it "seems enough". Stop only when the image tool itself refuses because a limit is reached, or when every pack is finished.

## Where things are

- Orders: 40 small text files, `pack_01.txt` to `pack_40.txt`, about 80 people each. Look for them in Google Drive in `oath-of-sand-art/orders/`; otherwise open
  `https://raw.githubusercontent.com/aminsadidi/oath-of-sand/claude/friendly-turing-cetejx/docs/faces/pack_01.txt` (change the number for the next pack).
- Every pack begins with its Drive folder and one COMMON text; then one line per person: `file name | description`.
- Results: Google Drive, folder `oath-of-sand-art/final/faces_N`, N as written in the pack. Create a missing folder. Use the folder `oath-of-sand-art` that already exists, never make a second one.
- Style samples (already there): `final/faces/gaul_showman.png`, `final/faces/nubian_veteran.png`, `final/faces/thracian_lioness.png`. Take light, brushwork, framing and background from them, **never the features**.

## The loop

1. Find your place: list the files in the `final/faces_N` folders. The next one is the first name of the lowest pack that is neither in Drive nor in `faces_problems.txt`. Never make a name twice, never replace a file.
2. Prompt = description + one space + COMMON, both word for word. Every picture is a new, separate generation from text. Never edit or vary an earlier portrait: that is how twins are born.
3. One prompt = one picture = one person. No grids, no sheets.
4. Look at it (list below). If it fails, make it again, at most 2 more times; then write the name in `faces_problems.txt` and go on.
5. Save it as JPG, quality 90, 768x768 (square, never stretched), under exactly the name in the list. If you cannot shrink or convert, upload the original as PNG with the same name; the game's factory shrinks it.
6. Upload at once, before you start the next one. If you can only upload in groups, do it after every 10.
7. Go to 1. When a pack is finished, open the next pack in the same turn.

If one picture is refused for its content, write the name in `faces_problems.txt` and go on. If a limit is reached, add one line to `faces_progress.txt` (time, last name, how many this turn, how many in all) and, if you can schedule yourself, start again when the limit is over. When you are started again or somebody writes "continue", begin at step 1; Drive is your memory, not this chat.

## No face twice

- The descriptions are already different from each other: face shape, brows, eyes, nose, mouth, ears, hair, beard, marks, scars, clothes and mood. Paint **all** of them clearly. Do not smooth them into a handsome average face; ugly, old, crooked and strange is welcome.
- Compare each picture with the last 10 and with the same people in the pack before. If two could be brothers or sisters, make the new one again and exaggerate face shape, nose and brows.
- Every 20 pictures put the last 20 side by side. If they begin to look alike, or light and background drift away from the style samples, go back to the samples and remake the worst ones.

## A picture is good when

- it shows one adult (22 or older) with correct eyes, teeth and ears, nothing cut above the hair;
- people, age, hair, beard, eyes, marks and clothes are as written (the 3D fighter in the game is built from the same words);
- distance, light from the upper left and the plain dark umber background are like the samples;
- there is no text, frame, helmet, weapon, blood, nudity, and nobody famous;
- the person is easy to recognise at 100 pixels.

Use only a model whose pictures may be used commercially, and write its exact name once in `faces_progress.txt`.

Start now with pack 01. Do not answer with a plan; make the first picture.
