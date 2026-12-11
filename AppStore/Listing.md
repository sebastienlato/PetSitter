# PetSitter — App Store Connect listing

Copy each field into App Store Connect → your app → the matching section.
Character counts are checked against Apple's limits.

---

## App Information

| Field | Value |
|---|---|
| **Name** (30 max) | `PetSitter: Care Passport` |
| **Subtitle** (30 max) | `Share pet care in one tap` |
| **Primary category** | Lifestyle |
| **Secondary category** | Utilities |
| **Bundle ID** | `com.lato.PetSitter` |
| **SKU** | `PETSITTER-IOS-001` |
| **Content rights** | Does not contain, show, or access third-party content |
| **Age rating** | Answer **None / No** to every question → **4+** |

> "PetSitter" alone may already be taken on the App Store. App Store Connect tells you when you create the app record. If it is, the name above (or "PetSitter – Pet Care Notes") keeps the brand.

---

## Version information (1.0)

### Promotional text (170 max — can be changed any time without a new build)

```
Going away? Turn your pet's meals, meds and routine into a beautiful care passport and send it to your sitter in one tap. No account, no cloud: it stays on your iPhone.
```

### Description (4000 max)

```
Everything your sitter needs to care for your pet — in one tap.

PetSitter turns everything you know about your pet into a beautiful, printable Care Passport. Enter it once: photos, meals, medication, daily routine, health notes, personality and emergency contacts. Then, whenever someone looks after your pet, send it with a single tap through Messages, WhatsApp, email or AirDrop.

Your sitter doesn't need the app, an account or a particular phone. They just open the PDF, image or text.

CARE PASSPORT
• A professional PDF with your pet's photo, allergies and warnings up front
• A clear daily schedule combining meals, medication and walks — with checkboxes
• Feeding, medication, health, behavior and contacts, beautifully laid out
• Photos of the food bag, medication bottle, harness and favorite toys
• One document for several pets at once

THREE WAYS TO SHARE
• Care Passport — a multi-page PDF, ready to print
• Quick Card — a single image that's perfect for a text message
• Plain text — paste it anywhere
Choose exactly what to include: leave out health details, the microchip number or contacts in one tap.

SITTING SESSIONS
Planning a weekend away? Create a session with the dates, the pets and the sitter's name, and add notes for this stay only ("ear drops until Sunday", "spare key under the blue pot"). Your permanent profiles stay untouched, and the sitter gets a personalized cover page.

TODAY
See every pet's day on one timeline, check off meals, meds and walks as you go, and know what's next at a glance.

MADE FOR EVERY KIND OF PET
Dogs, cats, rabbits, birds, fish and more — each with their own signature color.

PRIVATE BY DESIGN
• No account, no sign-up, no subscription
• Works fully offline
• Your information never leaves your device unless you share it
• No ads, no tracking, no analytics
• Optional Face ID lock
• Back up everything to a single file and restore it on a new iPhone

Create once. Update anytime. Share instantly.
```

### Keywords (100 max, comma-separated, no spaces)

```
dog,cat,petsitter,dogsitter,babysitter,care,medication,feeding,vet,schedule,routine,boarding,puppy
```

### What's New (version 1.0)

```
Welcome to PetSitter! Create a care passport for each pet and share it with your sitter in one tap.
```

| Field | Value |
|---|---|
| **Support URL** | `https://sebastienlato.github.io/PetSitter/AppStore/support.html` |
| **Marketing URL** | optional |
| **Privacy Policy URL** | `https://sebastienlato.github.io/PetSitter/AppStore/privacy-policy.html` |
| **Copyright** | `2026 Sebastien Lato` |
| **Version** | 1.0 (build 1) |

---

## App Privacy ("nutrition label")

App Store Connect → App Privacy → Get Started:

- **Do you or your third-party partners collect data from this app?** → **No, we do not collect data from this app.**

This matches the app's privacy manifest (`PrivacyInfo.xcprivacy`): no tracking, no collected data types, no tracking domains. The label will read **"Data Not Collected"**.

---

## Export compliance

Already answered in the build (`ITSAppUsesNonExemptEncryption = NO`), so App Store Connect won't ask on each upload. The app uses no encryption beyond what iOS provides.

---

## App Review information

**Sign-in required:** No.

**Notes for the reviewer:**

```
PetSitter works entirely offline and requires no account.

To try it: tap "Add your first pet", enter a name and tap Save. Open the pet and use the Edit buttons to add a meal, a medication and a walk. They appear in its daily schedule and on the Today tab.

Key flows:
1. My Pets → tap a pet to see its care profile.
2. Tap "Share Care Passport" to choose pets, a format (PDF, image or text) and what to include, then share through the standard iOS share sheet.
3. Sessions → "+" to create a sitting session with dates, a sitter and temporary notes, then share it as a care package.
4. Today → tap a task to check it off.

Permissions: the camera is only used when the user chooses "Take Photo" for a pet picture. Face ID is only used if the user turns on "Lock with Face ID" in Settings. No data is sent off the device unless the user shares it.
```

**Contact information:** your name, phone and email (only visible to Apple).

---

## Screenshots

Ready-to-upload files in `AppStore/Screenshots/` (JPEG, no transparency):

| Device slot in App Store Connect | Folder | Size |
|---|---|---|
| iPhone 6.9" Display | `iPhone-6.9/` (6 images) | 1320 × 2868 |
| iPad 13" Display | `iPad-13/` (4 images) | 2064 × 2752 |

App Store Connect scales these down for smaller devices automatically.

Suggested order and captions, if you later add a caption frame:

1. **My Pets** — "Your little family, all in one place"
2. **Care profile** — "Allergies and warnings, front and center"
3. **Daily schedule** — "Meals, meds and walks on one timeline"
4. **Share** — "PDF, image or text — you choose what to share"
5. **Care Passport** — "A beautiful passport your sitter will love"
6. **Today** — "Check off care as you go"

The screenshots use example pets, which have illustrated placeholders instead of photos. They only exist in debug builds; the App Store version starts empty. Screenshots with real photos of your own dogs will convert better. To retake them, see `README.md`.

---

# French listing — Français (Canada) and Français (France)

In App Store Connect, add a localization (App Information → Localizable Information → **+**) for **French (Canada)** and, if you also want France, **French**. Paste the same text in both. The app itself is written in Québec-friendly French (déjeuner / dîner / souper, fin de semaine, courriel), which reads naturally to Canadian users and is still understood in France.

| Field | Value |
|---|---|
| **Name** (30 max) | `PetSitter: Passeport de soins` |
| **Subtitle** (30 max) | `Les soins de votre animal` |
| **Privacy Policy URL** | `https://sebastienlato.github.io/PetSitter/AppStore/fr/privacy-policy.html` |
| **Support URL** | `https://sebastienlato.github.io/PetSitter/AppStore/fr/support.html` |

### Promotional text (170 max)

```
Vous partez? Transformez les repas, médicaments et la routine de votre animal en un magnifique passeport de soins, envoyé à votre gardien en un geste. Sans compte.
```

### Description

```
Tout ce dont votre gardien a besoin pour prendre soin de votre animal — en un geste.

PetSitter transforme tout ce que vous savez sur votre animal en un magnifique passeport de soins, prêt à imprimer. Entrez l’information une seule fois : photos, repas, médicaments, routine quotidienne, santé, personnalité et contacts d’urgence. Ensuite, chaque fois que quelqu’un garde votre animal, envoyez-le en un geste par Messages, WhatsApp, courriel ou AirDrop.

Votre gardien n’a besoin ni de l’app, ni d’un compte, ni d’un téléphone en particulier. Il ouvre simplement le PDF, l’image ou le texte.

PASSEPORT DE SOINS
• Un PDF professionnel avec la photo de votre animal, ses allergies et ses mises en garde en premier
• Un horaire clair qui combine repas, médicaments et promenades — avec cases à cocher
• Alimentation, médicaments, santé, comportement et contacts, joliment présentés
• Des photos du sac de nourriture, du flacon de médicament, du harnais et des jouets préférés
• Un seul document pour plusieurs animaux

TROIS FAÇONS DE PARTAGER
• Passeport de soins — un PDF de plusieurs pages, prêt à imprimer
• Fiche express — une seule image, parfaite pour un texto
• Texte simple — à coller n’importe où
Choisissez exactement quoi inclure : retirez les détails de santé, le numéro de micropuce ou les contacts d’un simple geste.

GARDES
Vous partez la fin de semaine? Créez une garde avec les dates, les animaux et le nom du gardien, et ajoutez des notes pour ce séjour seulement (« gouttes pour les oreilles jusqu’à dimanche », « clé de secours sous le pot bleu »). Les fiches permanentes restent intactes, et le gardien reçoit une page couverture personnalisée.

AUJOURD’HUI
Voyez la journée de tous vos animaux sur un seul horaire, cochez les repas, médicaments et promenades au fur et à mesure, et sachez ce qui s’en vient d’un coup d’œil.

POUR TOUS LES ANIMAUX
Chiens, chats, lapins, oiseaux, poissons et plus — chacun avec sa propre couleur signature.

CONFIDENTIEL DÈS LA CONCEPTION
• Aucun compte, aucune inscription, aucun abonnement
• Fonctionne entièrement hors ligne
• Vos informations ne quittent jamais votre appareil, sauf si vous les partagez
• Pas de publicité, pas de pistage, pas d’analytique
• Verrouillage Face ID optionnel
• Sauvegardez tout dans un seul fichier et restaurez-le sur un nouvel iPhone

Créez une fois. Mettez à jour en tout temps. Partagez instantanément.
```

### Keywords (100 max)

```
chien,chat,gardiennage,gardien,soins,médicament,vétérinaire,horaire,repas,chiot,pension,garde
```

### What's New (1.0)

```
Bienvenue dans PetSitter! Créez un passeport de soins pour chaque animal et partagez-le avec votre gardien en un geste.
```

### Screenshots

French screenshots are in `AppStore/Screenshots/fr/`: 6 for iPhone 6.9" and 2 for iPad 13". For any size you don't upload, App Store Connect uses the English ones.

### Review notes

The English review notes are enough. Reviewers can switch the device language to check the French version.
