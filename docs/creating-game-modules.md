# Creating a game module

A game module needs a manifest, reliable process/config detection, a narrow known-key parser, a pre-change diff, a unique backup, post-write validation, and rollback. It must preserve unknown settings and line content wherever possible. Never edit while the game is open, modify executables or anti-cheat, or copy an entire profile blindly between machines.

Add fixtures that contain unknown keys, Unicode paths, duplicate/missing known keys, malformed input, `-WhatIf`, and rollback. Document game-version assumptions and mark unverified behavior experimental.
