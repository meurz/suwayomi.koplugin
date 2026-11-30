package.path = "?.lua;" .. package.path
local Scroll = require("suwayomi/ui/chapter_scroll")
local function rows(ids)
    local result = {}
    for i, id in ipairs(ids) do
        result[i] = { key = Scroll.rowKey({chapter={id=id}}, i), top=(i-1)*80, bottom=i*80 }
    end
    return result
end
describe("chapter scroll position", function()
    it("keeps the same chapter and inset when earlier chapters are inserted", function()
        local anchor=Scroll.captureAnchor(rows({1,2,3,4,5}), 95)
        assert.are.equal(175, Scroll.resolveOffset(rows({0,1,2,3,4,5}), anchor, nil, 95, 160))
    end)
    it("clamps a shorter refreshed list without overscrolling", function()
        assert.are.equal(80, Scroll.resolveOffset(rows({1,2,3}), {key="chapter:8",inset=20}, nil, 580, 160))
    end)
    it("reveals the returned chapter instead of retaining an unrelated offset", function()
        assert.are.equal(240, Scroll.resolveOffset(rows({1,2,3,4,5,6}), nil, 4, 0, 160))
    end)
    it("handles an empty or single chapter list", function()
        assert.are.equal(0, Scroll.resolveOffset({}, nil, nil, 120, 800))
        assert.are.equal(0, Scroll.resolveOffset(rows({1}), nil, 1, 0, 800))
    end)
end)
