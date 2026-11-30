-- Boundary: vertically scrolling chapter lists.
-- Responsibility: clip rows below a fixed title and retain their position on refresh.
-- Owned state: the native ScrollableContainer and stable row anchors for each menu.
-- Dependencies: KOReader's scrolling, layout and gesture handling; caller-owned rows.
-- External data: chapter identifiers are opaque anchor keys; callbacks remain with the menu.
local ChapterScroll = {}

function ChapterScroll.rowKey(item, index)
    local chapter = type(item) == "table" and item.chapter
    return chapter and chapter.id ~= nil and "chapter:" .. tostring(chapter.id) or "row:" .. index
end

function ChapterScroll.captureAnchor(rows, offset)
    for _, row in ipairs(rows or {}) do
        if row.bottom > offset then
            return { key = row.key, inset = math.max(0, offset - row.top) }
        end
    end
end

function ChapterScroll.resolveOffset(rows, anchor, itemnumber, previous, viewport_height)
    local height = rows[#rows] and rows[#rows].bottom or 0
    local target = previous or 0
    if itemnumber and rows[itemnumber] then
        target = rows[itemnumber].top
    elseif anchor then
        for _, row in ipairs(rows) do
            if row.key == anchor.key then
                target = row.top + math.min(anchor.inset, row.bottom - row.top - 1)
                break
            end
        end
    end
    return math.max(0, math.min(target, math.max(0, height - viewport_height)))
end

function ChapterScroll.update(menu, renderer)
    local Geom = require("ui/geometry")
    local ScrollableContainer = require("ui/widget/container/scrollablecontainer")
    local FrameContainer = require("ui/widget/container/framecontainer")
    local VerticalGroup = require("ui/widget/verticalgroup")
    local Blitbuffer = require("ffi/blitbuffer")
    local UIManager = require("ui/uimanager")
    local old = menu._suwayomi_scroller
    local previous = old and old:getScrolledOffset().y or 0
    local anchor = ChapterScroll.captureAnchor(menu._suwayomi_scroll_rows, previous)
    local header_height = menu.title_bar:getSize().h
    local viewport_height = math.max(1, menu.inner_dimen.h - header_height)
    local row_height = renderer.row_height
    local scrollbar_width = ScrollableContainer:getScrollbarWidth()
    local width = math.max(1, menu.inner_dimen.w - scrollbar_width)
    local group = VerticalGroup:new{ align = "left" }
    local rows, visible_items = {}, {}
    menu.layout = {}
    menu._suwayomi_base_item_height = row_height
    menu.item_width = width
    menu.item_height = row_height
    menu.perpage = math.max(1, math.floor(viewport_height / row_height))
    menu.page_items = nil
    menu.page, menu.page_num = 1, 1
    for index, item in ipairs(menu.item_table) do
        item.idx = index
        local widget = renderer.make_row(item, index, width, row_height)
        group[#group + 1] = widget
        menu.layout[#menu.layout + 1] = { widget }
        rows[#rows + 1] = {
            key = ChapterScroll.rowKey(item, index),
            top = (index - 1) * row_height,
            bottom = index * row_height,
        }
    end
    local pending = menu._suwayomi_pending_itemnumber
    menu._suwayomi_pending_itemnumber = nil
    local offset = ChapterScroll.resolveOffset(rows, anchor, pending, previous, viewport_height)
    local scroller = ScrollableContainer:new{
        dimen = Geom:new{ w = menu.inner_dimen.w, h = viewport_height },
        show_parent = menu,
        swipe_full_view = false,
        group,
    }
    scroller:setScrolledOffset(Geom:new{ x = 0, y = offset })
    menu._suwayomi_scroller = scroller
    menu._suwayomi_scroll_rows = rows
    menu.cropping_widget = scroller
    menu.item_group = group
    menu.content_group = VerticalGroup:new{ align = "left", menu.title_bar, scroller }
    menu[1] = FrameContainer:new{
        dimen = menu.inner_dimen:copy(),
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0, padding = 0, margin = 0,
        menu.content_group,
    }
    -- Device page keys still work; touch gestures are handled by the native scroller.
    menu.onNextPage = function() scroller:onScrollPageDown(); return true end
    menu.onPrevPage = function() scroller:onScrollPageUp(); return true end
    menu.onFirstPage = function()
        scroller:setScrolledOffset(Geom:new{ x = 0, y = 0 })
        UIManager:setDirty(menu, "ui")
        return true
    end
    menu.onLastPage = function()
        scroller:setScrolledOffset(Geom:new{ x = 0, y = math.max(0, #rows * row_height - viewport_height) })
        UIManager:setDirty(menu, "ui")
        return true
    end
    menu:mergeTitleBarIntoLayout()
    if old then old:free() end
    for index, row in ipairs(rows) do
        if row.bottom > offset and row.top < offset + viewport_height then
            visible_items[#visible_items + 1] = menu.item_table[index]
        end
    end
    UIManager:setDirty(menu.show_parent, "ui", menu.dimen)
    renderer.visible(visible_items)
end

return ChapterScroll
