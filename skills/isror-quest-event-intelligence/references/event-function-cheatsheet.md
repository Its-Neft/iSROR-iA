# Event Function Cheatsheet

This file captures real event script patterns observed in `Event\@SN_QEV_CH_EVENT_TRADE.lua` and `@Eventlist.lua`.

## Event registration

Observed in `@Eventlist.lua`:

```lua
LuaInsertEvent(TYPE_ID, "Event.sct", "QEV_CH_EVENT_TRADE")
```

## Event bootstrap

```lua
function QEV_CH_EVENT_TRADE()
    EventID = 40001
    SetEventOne(EventID, "SN_QEV_CH_EVENT_TRADE", 1, 1, 0)
    SetEventTwo(2, "SN_TALK_TRADE_B", "SN_TALK_COMMON_EXIT")
    NPC_COUNT = 1
    LuaInsertNpc(NPC_COUNT, "NPC_CH_GACHA_OPERATOR")
end
```

## Event menu strings

```lua
InsertMenuStringList("NPC_CH_GACHA_OPERATOR", 5,
    "EVENT_MENUSTRING_GREETING", "SN_NPC_CH_CAGHA_OPERATOR_QS",
    "EVENT_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_TRADE_A",
    "EVENT_MENUSTRING_NOT_ACHIEVED", "SN_TALK_TRADE_E",
    "EVENT_MENUSTRING_INVENTORY_FULL", "SN_TALK_TRADE_D",
    "EVENT_MENUSTRING_ACHIEVED", "SN_TALK_TRADE_C")
```

## Conversation callback registration

```lua
CONVERSATION_SINGLE = 0
LuaInsertFunctionStringList(1, "CONVERSATION_SINGLE", "TRADE_Conversation")
```

## Inventory and item checks

Observed helper calls:

```lua
LuaEventInQuireSameItem(0, "ITEM_TRADE_STATEMENT", INQUIRE_SAMEITEM_OP_COUNT_ALL_SAMEITEM, -1)
LuaDelItem_EXT(0, slot, 1, SYSOP_REASON_Event, 0)
LuaGetCountEmptyInventory(0, -1)
LuaAddItem_EXT(EventID, 0, RewardItemCount, SYSOP_REASON_Event, FALSE, FALSE, i + TRADE_JOB)
```

## Menu flow helpers

Observed conversation helpers:

```lua
NpcHandlerNum = LuaNpcHandlerNum()
LuaSetCurPage(CurPage)
LuaGetCurPage()
LuaGetEventMenuResponse()
LuaShowMenu(CurString, EventID, SelectionList_CommonIndex, Button, NpcHandlerNum)
LuaTerminateMenu()
```

## Event design guidance

Use native event-style conversations when:

- the script is NPC-driven and menu-heavy
- the flow depends on checking inventory contents at runtime
- rewards are dynamic or random
- item deletion and reward addition happen inside the event callback

Prefer normal quest files instead when the design is a standard accept / progress / complete quest line.