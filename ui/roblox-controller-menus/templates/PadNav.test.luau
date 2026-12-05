-- TEMPLATE: put in tests/ and point this at where PadNav.luau lives. Run: lune run tests/PadNav.test.luau
local PadNav = require("../src/client/PadNav")

local function r(x: number, y: number, w: number, h: number)
	return { x = x, y = y, w = w, h = h }
end

-- A Rewards-like page: 3 tabs, the X in the top right, 2 rows of 5 cards, card 2's CLAIM button in place of it.
local rects = {
	r(20, 76, 200, 44), -- 1 tab 1
	r(230, 76, 200, 44), -- 2 tab 2
	r(440, 76, 200, 44), -- 3 tab 3
	r(900, 10, 52, 52), -- 4 the X
	r(20, 130, 170, 200), -- 5 card 1
	r(210, 282, 150, 38), -- 6 card 2's CLAIM
	r(390, 130, 170, 200), -- 7 card 3
	r(580, 130, 170, 200), -- 8 card 4
	r(770, 130, 170, 200), -- 9 card 5
	r(20, 340, 170, 200), -- 10 card 6
	r(770, 340, 170, 200), -- 11 card 10
}
local function go(from: number, direction: string): number?
	local others, map = {}, {}
	for index, rect in rects do
		if index ~= from then
			table.insert(others, rect)
			table.insert(map, index)
		end
	end
	local picked = PadNav.pick(rects[from], others, direction)
	return if picked then map[picked] else nil
end

assert(go(5, "Right") == 6, "right from a card is the next card's CLAIM, not a tab")
assert(go(6, "Right") == 7, "right from a CLAIM is the next card")
assert(go(8, "Left") == 7, "left is the card on the left")
assert(go(9, "Right") == nil, "right of the last card is nothing: not up to the X (the menu links it)")
assert(go(3, "Right") == 4, "right of the last tab is the X, level with it")
assert(go(5, "Left") == nil, "nothing left of the first card (the menu links its tab)")
assert(go(5, "Down") == 10, "down stays in the column")
assert(go(10, "Up") == 5, "up stays in the column")
assert(go(5, "Up") == 1, "up from the top row is the tab over it")
assert(go(1, "Right") == 2, "tabs move along the row")
assert(go(1, "Down") == 5, "down from a tab is the card under it")
assert(go(4, "Down") == 9, "down from the X is the card under it")
assert(go(11, "Down") == nil, "nothing under the last row")

print("PadNav: ok")
