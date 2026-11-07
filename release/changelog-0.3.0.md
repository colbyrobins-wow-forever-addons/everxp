# 0.3.0

- Added a **kills to next level** estimate. After each kill, EverXP divides the
  XP you still need by the XP from that kill and shows the result on the XP bar
  (for example, `~38 kills`) and in the hover tooltip.
- Only mob kills update the estimate. Quest and exploration XP do not.
- The estimate appears after your first kill each session and updates with
  every kill.

Estimate note: kill XP includes any rested bonus, so the estimate rises once
rested XP runs out. The last kill is not saved across `/reload` or logout.

Targets Forever beta 1.60.1, interface 16001. Three Lua test suites pass locally.
