The Living Deck
===============

.. image:: docs/preview/cover.webp
   :alt: The Living Deck title screen with Purl, Sedge and Knell on three illustrated cards over a moonlit marsh.
   :target: docs/preview/cover.webp

An offline, single-player deck and bullet-hell game built with Godot 4.5.1.
Guide Lio and three animal companions through a six-stop migration and seven
boss encounters. Place the cards to protect the route, then call on the same
companions to break each guardian's seals.

.. list-table::

   * - .. image:: docs/preview/field-journal.webp
          :alt: Lio leaps across a page of the field journal as Sedge lifts the corner and Purl flies out.
          :target: docs/preview/field-journal.webp

       **Field journal**

     - .. image:: docs/preview/rookery.webp
          :alt: Vesper aims a fan of quills at Lio at sunrise over the Rookery.
          :target: docs/preview/rookery.webp

       **The Rookery**

   * - .. image:: docs/preview/pearl-reef.webp
          :alt: Lio jumps between bouncing pearls from the spiral-shelled Brine in the submerged ruins.
          :target: docs/preview/pearl-reef.webp

       **Pearl Reef**

     - .. image:: docs/preview/storm-spire.webp
          :alt: Tempest sends lightning across the hanging bridges as Lio breaks the final seal.
          :target: docs/preview/storm-spire.webp

       **Storm Spire**

**This repository contains the source code.** You can run the combat simulation
and replay tests from a fresh clone. Playing the illustrated game requires the
separate local media files described below.

Run the simulation tests
------------------------

Install the standard Godot 4.5.1 editor. With Git, Bash and GNU ``timeout``
available, run these commands in a terminal.

.. code-block:: bash

   git clone https://github.com/Scalcaneo/the-living-deck.git
   cd the-living-deck
   ./verify.sh --rules-only

The script looks for ``.tools/godot`` and then ``godot`` on your path.
Set ``GODOT`` to the editor executable to override that choice. On Windows,
you can also run the replay test directly from the project directory with
the Godot console executable on your path.

.. code-block:: text

   godot --headless --fixed-fps 60 --script tests/rules_replay.gd -- --test

The replay test takes each boss through 60 viable card arrangements.
It repeats winning inputs with the animal calls removed to check that the
player cannot bypass the seals. Other tests cover save recovery, the field
lesson and attack timing.

Play from a complete working copy
---------------------------------

1. Copy the following paths from an authorized full project into the same
   locations in the checkout. Include the associated ``.import`` files.

   - ``assets/field.png`` and ``assets/field.png.import``
   - ``assets/fonts/``, ``assets/marsh/`` and ``assets/portraits/``
   - ``sound/music/`` and ``sound/strokes/``

2. Import ``project.godot`` in Godot 4.5.1 and press **F5**. The desktop
   game runs offline on Windows and Linux.
3. Choose **Begin journey** or **Practice → Field lesson**. Practice has
   its own save slot.

Use **A/D** to move, **Space** to jump and **Shift** to dash. Select a card
with **Q/R** and press **E** when its signal turns gold. Sedge leaps over
tides, Purl catches swarms and Knell shields against crushing waves. A counter
clears bullets and returns one ink. Fire with **J** when the core turns green.
Use **Esc** for the guide and settings.

Development
-----------

- ``rules/`` contains the 60 Hz simulation, progression and boss attacks.
- ``main.gd``, ``bindings.gd`` and ``archive.gd`` handle the game loop, input and saves.
- ``art/``, ``ui/`` and ``sound/`` contain the drawing, animation and audio code.
- ``tests/`` contains runnable tests and the recorded inputs for all seven fights.
- ``production/`` contains the landscape generators and desktop export scripts.

With the local media installed, run ``./verify.sh`` for the full headless
suite. Use ``./verify.sh --art`` with a display to regenerate the inspection
sheets. The score mastering script requires separate lossless recordings.
They are unnecessary for playback or testing.

For a desktop ZIP, place the matching Godot 4.5.1 release template in
``.tools/`` as ``linux_release.x86_64`` or ``windows_release_x86_64.exe``.
Set ``GODOT`` to the editor executable and run ``python3 production/linux.py``
or ``python3 production/windows.py``. Packages are written to ``build/``.

License
-------

The `project license <LICENSE>`_ allows personal, noncommercial play and
study only. Redistribution and commercial use require prior written
permission. The `credits <assets/CREDITS.txt>`_ list the engine and
typeface notices.
