**Vier Graustufen auf dem SM124: Funktioniert das auch für eure Augen?**

Der SM124 kann nur Schwarz und Weiß. Jeder Pixel ist an oder aus, und Grau muss man mit Punktmustern nachahmen. Er baut sein Bild aber 71-mal pro Sekunde neu auf, und das lässt sich ausnutzen: Ist ein Pixel nur in einem von drei Bildern schwarz, sieht das Auge Hellgrau. Ist er in zwei von drei Bildern schwarz, sieht es Dunkelgrau. Zusammen mit Schwarz und Weiß sind das vier Stufen.

Angefangen hat es mit einem kleinen Testprogramm, das ein Graustufenbild auf diese Weise anzeigt. Ich wollte wissen, ob das auf einem echten SM124 überhaupt erträglich ist. War es, also habe ich es in EmuTOS eingebaut. Das Ergebnis ist **EmuGrey**, eine inoffizielle Version von EmuTOS 1.4 für ST, STE und Mega STE.

Das Schöne daran: Die Programme müssen davon nichts wissen. EmuGrey gibt ihnen einen gewöhnlichen GEM-Bildschirm mit 640x400 Pixeln und vier Farben und erledigt den Rest im Hintergrund. Saubere GEM-Programme, die über GEM zeichnen und nach der Zahl der Farben fragen, nutzen das einfach, ganz ohne Änderung. Programme, die direkt in den Bildschirmspeicher schreiben, funktionieren damit nicht.

Der Haken ist das Flimmern. Wären alle grauen Pixel im selben Moment schwarz, würden ganze Flächen flackern. Deshalb wechseln sich benachbarte Pixel ab, und dafür gibt es viele mögliche Muster. Ich habe etliche ausprobiert, und **für mich funktioniert es, auf meinen SM124**, mit meinen eigenen Programmen. Aber das sind meine Augen, meine Monitore und mein Zimmer. **Jetzt möchte ich wissen, ob es auch für andere funktioniert.**

Dafür habe ich eine Testdiskette gemacht. Mit ihr könnt ihr zwischen fünf Mustern, A bis E, umschalten, während eure Programme laufen.

**Warnung: Die Pixel flimmern etwa 24-mal pro Sekunde. Bitte macht nicht mit, wenn ihr empfindlich auf flackerndes Licht reagiert.**

**Ihr braucht:** einen ST, STE oder Mega STE mit mindestens 1 MB, ein doppelseitiges Laufwerk oder einen Floppy-Emulator und einen echten Monochrom-Monitor. Ein Emulator kann nicht zeigen, wie die Muster wirklich aussehen.

**So geht der Test (etwa 10 Minuten):**

1. Das 720-KB-Image für eure Tastatur herunterladen: [Deutsch](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-de.st), [UK](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-uk.st) oder [US](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-us.st).
2. Mit der Diskette in Laufwerk A einen Reset machen. **Wenn ihr eine Festplatte habt, drückt im Startbild von EmuGrey die Taste A.**
3. GREYVIEW.PRG starten, im ersten Menü EmuGrey wählen und A bis E anklicken.
4. Dann dasselbe in euren eigenen Programmen. Das ist der wichtigste Teil.

Der Start von der Diskette ändert nichts an eurem Rechner. Diskette raus, Reset, und alles ist wie vorher.

**Das möchte ich gern wissen:**

1. Rechner, TOS-Version und genauer Monitor
2. Welches Muster würdet ihr jeden Tag benutzen?
3. Ist eines davon für euch unbrauchbar? Warum?
4. Welche eigenen Programme habt ihr ausprobiert, und sah etwas falsch aus? Wenn ja, schaut bitte noch einmal in Schwarzweiß nach (im Startbild 1 drücken, mit Festplatte erst 1, dann A) und in eurem normalen System.
5. Was euch sonst noch auffällt

Auch „Keines, es flimmert mir zu sehr“ ist eine nützliche Antwort. Antwortet bitte [mit diesem Formular](https://github.com/udoschneider/emugrey/issues/new?template=pattern-test.yml) (die Fragen sind auf Englisch, antworten könnt ihr gern auf Deutsch) oder einfach hier im Thread. Eure Antworten können das voreingestellte Muster ändern und auch, welche Muster drinbleiben.

Bilder, Details und Hilfe zu Festplatten (auf Englisch): https://github.com/udoschneider/emugrey/tree/main/testdisk
Eine deutsche Anleitung liegt als LIESMICH.TXT auf der Diskette.
