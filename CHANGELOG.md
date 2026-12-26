# Changelog

## 1.1.1

- The second money format no longer rounds prices up. It leaves out copper from 1 gold and silver from 100 gold instead, like Gnomish Inbox Shrinker.

## 1.1.0

- Unlearned recipes, toys and heirlooms are no longer highlighted.
- Mounts, pets and cosmetics you already have are now grayed out, like recipes, toys and heirlooms already were. The icon is gray too, and a new option turns this off.
- New option for the highlight color of items you can't use.
- The separator in large numbers, comma or space, is now a setting of its own instead of part of the money format. It also applies to other currencies.
- The preview in the options also shows a mount that costs Timewarped Badges.
- Other currencies use the same font size as money.

## 1.0.0

First release of this fork of Tekkub's Gnomish Vendor Shrinker, updated for WoW 12.1.7. The original addon's history is in `changelog.txt` in the repository.

- Works on current retail again.
- New options panel under Options > AddOns, with a preview:
  - Size: small, medium (default) or large rows.
  - Money format: coin icons, rounded up coins, or two compact formats, each with commas or spaces.
  - Stack splitting: the arrow button, shift-right-click, or either one (default).
- New scroll bar and search box in Blizzard's current style.
- Long item names wrap instead of running over the price.
- Costs you can't afford stand out in a stronger red, and unusable items have a softer background.
- Rows use the full width when there is nothing to scroll.
- The quantity box always buys the item it was opened for, even if you scroll the list.
- The stack size on the buyback button is as large as on other items.
