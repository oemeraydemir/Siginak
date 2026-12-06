# Sığınak — Lottie Animasyon AI Promptları

Animasyonları üretmek için bu araçları kullan:

## Araçlar

| Araç | URL | Fiyat |
|---|---|---|
| LottieFiles AI | https://lottiefiles.com/ai | Ücretsiz |
| Rive | https://rive.app | Ücretsiz plan var |
| Jitter | https://jitter.video | Ücretsiz plan var |

Üretilen `.json` dosyasını → `assets/animations/` klasörüne koy.
Dosya yoksa uygulama otomatik olarak CustomPainter fallback'e geçer.

---

## PROMPT 1 — tourniquet.json

```
Medical tourniquet application animation for a mobile app. Dark background (#080810).
Scene: A human arm shown horizontally at center. 
Animation sequence over 4 seconds loop:
1. A green military-style tourniquet band slides from right to position 5-7cm above a small red wound dot on the arm.
2. A yellow metal windlass rod rotates clockwise 2.5 full turns, visually tightening the band.
3. A red blood drop beneath the wound gradually fades and disappears.
4. A small red heart pulse indicator on the left of the arm slows and stops.
5. A green checkmark "✓" and text "Bleeding stopped" fades in.
A thin progress bar at the bottom fills from left to right over 4 seconds.
Style: Clean medical illustration, dark background, minimal. 
Colors: green band, yellow windlass, red wound/pulse, white labels.
Export as Lottie JSON.
```

---

## PROMPT 2 — cpr.json

```
CPR chest compression animation for a medical mobile app. Dark background.
Scene: Top-down view of a person lying flat.
Animation sequence (6 second loop):
1. Rescuer's two stacked hands positioned on center of chest.
2. Rhythmic compressions at 100/min — chest visibly depresses 5-6cm and springs back.
3. A simple EKG line runs across the top (flat at start, gains rhythm after compressions).
4. Counter shows "1/30... 2/30... 30/30" compressions.
5. Two breath icons appear briefly (mouth-to-mouth phase), then compression cycle repeats.
6. BPM counter shown: starts at 0, reaches 100+ after CPR begins.
Style: Professional medical illustration, dark theme, pink/red accent colors.
Export as Lottie JSON.
```

---

## PROMPT 3 — heimlich.json

```
Heimlich maneuver choking rescue animation. Dark background.
Scene: Side view of choking victim (standing) with rescuer directly behind.
Animation (4 second loop):
1. Rescuer's arms wrap around victim's waist.
2. Fists position 2 fingers above navel (naval area highlighted with circle).
3. 5 rapid inward-upward thrusts shown with bold motion lines and yellow arrows.
4. On 5th thrust: small orange square object flies upward out of victim's open mouth with trail.
5. Victim color changes from pale/blue tint to normal.
Bold upward yellow arrows show thrust direction on each thrust.
Style: Dark theme, medical illustration, purple/violet accents.
Export as Lottie JSON.
```

---

## PROMPT 4 — recovery.json

```
Recovery position (stable side position) medical tutorial animation. Dark background.
Step-by-step animation (5 second loop):
Step 1 (0-1.2s): Unconscious person lying flat on back. Near arm extends at right angle — checkmark appears.
Step 2 (1.2-2.4s): Far knee bends up — checkmark appears.
Step 3 (2.4-3.8s): Person smoothly rolls onto side into stable recovery position — checkmark appears.
Step 4 (3.8-5s): Head gently tilts back, mouth slightly opens, green airway-open arrow animates from throat upward.
Soft breathing animation (subtle chest rise) visible after position achieved.
Small numbered step badges (1,2,3,4) appear and check off as each step completes.
Style: Muted blue-grey person, dark background, green checkmarks, calm medical feel.
Export as Lottie JSON.
```

---

## PROMPT 5 — splint.json

```
Fracture splinting medical tutorial animation. Dark background.
Scene: Vertical view of an injured arm with a visible red fracture line.
Animation sequence (5 second loop):
1 (0-1s): Two wooden splint boards appear on either side of the arm — slide in from left and right.
2 (1-2s): First cream/yellow bandage wraps around the arm at top — wrapping motion with visible layering.
3 (2-3s): Second bandage wraps at middle.
4 (3-4s): Third bandage wraps at bottom. Fracture line fades away.
5 (4-5s): Fingertip at bottom of arm glows green (circulation check). Text "Circ ✓" appears.
Small numbered badges (1, 2, 3) label each bandage.
"← 1 finger test →" label with arrows appears briefly when bandages complete.
Style: Earth tones for arm, cream/yellow bandages, dark background, orange accents.
Export as Lottie JSON.
```

---

## Dosya Konumları

```
assets/
  animations/
    tourniquet.json
    cpr.json
    heimlich.json
    recovery.json
    splint.json
```

## pubspec.yaml (zaten eklendi)
```yaml
  lottie: ^3.1.0

flutter:
  assets:
    - assets/animations/
```
