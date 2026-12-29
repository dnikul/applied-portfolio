# Flappy Red · What should survive a refresh?

[Play Flappy Red](https://dnikul.github.io/applied-portfolio/flappy-red/)

**University team project** · JavaScript, HTML5 Canvas and local storage

Our browser game combines a short arcade round with longer-term progression. Players collect eggs, unlock characters and choose which one to use.

| Lifetime | Examples | Storage |
| :--- | :--- | :--- |
| One frame | Drawing coordinates | Canvas rendering |
| One round | Position, velocity, current score | In-memory game state |
| Across sessions | Best score, egg balance, unlocked and equipped characters | Browser local storage |

A useful acceptance test is to unlock a character, equip it, refresh the page and start again. The character should stay selected, the purchase should be charged once and the new round should start at zero.

For a future iteration I would test missing and malformed saves, including a selected character that no longer appears in the unlocked list.

[← Back to portfolio](../README.md)
