function QEV_TEMPLATE_EXCHANGE_001()
    EventID = 50002
    SetEventOne(EventID, "SN_QEV_TEMPLATE_EXCHANGE_001", 1, 1, 0)
    SetEventTwo(2, "SN_TALK_QEV_TEMPLATE_EXCHANGE_001_EXIT", "SN_TALK_COMMON_EXIT")
    NPC_COUNT = 1
    LuaInsertNpc(NPC_COUNT, "NPC_EVENT_CODE")
    InsertPayItemCodeName(2, "ITEM_REWARD_CODE_A", "ITEM_REWARD_CODE_B")
    InsertMenuStringList("NPC_EVENT_CODE", 5, "EVENT_MENUSTRING_GREETING", "SN_NPC_EVENT_CODE_QS", "EVENT_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_QEV_TEMPLATE_EXCHANGE_001_01", "EVENT_MENUSTRING_NOT_ACHIEVED", "SN_TALK_QEV_TEMPLATE_EXCHANGE_001_02", "EVENT_MENUSTRING_INVENTORY_FULL", "SN_TALK_QEV_TEMPLATE_EXCHANGE_001_03", "EVENT_MENUSTRING_ACHIEVED", "SN_TALK_QEV_TEMPLATE_EXCHANGE_001_04")
    CONVERSATION_SINGLE = 0
    LuaInsertFunctionStringList(1, "CONVERSATION_SINGLE", "TEMPLATE_EXCHANGE_Conversation")
end

function TEMPLATE_EXCHANGE_HasRequiredItem()
    return 0 < LuaEventInQuireSameItem(0, "ITEM_REQUIRED_CODE", INQUIRE_SAMEITEM_OP_COUNT_ALL_SAMEITEM, -1)
end

function TEMPLATE_EXCHANGE_DeleteRequiredItem()
    slot = LuaEventInQuireSameItem(0, "ITEM_REQUIRED_CODE", INQUIRE_SAMEITEM_OP_FIND_FIRST_SLOT, 0)
    if 0 <= slot then
        LuaDelItem_EXT(0, slot, 1, SYSOP_REASON_Event, 0)
    end
end

function TEMPLATE_EXCHANGE_GiveReward()
    EventID = 50002
    RewardItemCount = 1
    if 0 < LuaGetCountEmptyInventory(0, -1) then
        LuaAddItem_EXT(EventID, 0, RewardItemCount, SYSOP_REASON_Event, FALSE, FALSE, 1)
    end
end

function TEMPLATE_EXCHANGE_Conversation(EventID_Sub, CharName)
    CONVERSATION_START = 0
    CONVERSATION_RESPONSE = 2
    EventID = 50002
    NpcHandlerNum = LuaNpcHandlerNum()

    if CONVERSATION_START == EventID_Sub and CharName == "NPC_EVENT_CODE" then
        CurPage = 1
        LuaSetCurPage(CurPage)
        CurString = 5
        SelectionList_CommonIndex = 0
        Button = 2
        LuaShowMenu(CurString, EventID, SelectionList_CommonIndex, Button, NpcHandlerNum)
        return
    end

    if CONVERSATION_RESPONSE == EventID_Sub then
        MenuOffset = LuaGetEventMenuResponse()
        MenuOffset = MenuOffset - TALK_RESPONSE_LIST_BASE
        if LuaGetCurPage() == 1 and MenuOffset == 0 then
            if not TEMPLATE_EXCHANGE_HasRequiredItem() then
                CurPage = 2
                LuaSetCurPage(CurPage)
                CurString = 2
                SelectionList_CommonIndex = 1
                Button = 1
                LuaShowMenu(CurString, EventID, SelectionList_CommonIndex, Button, NpcHandlerNum)
                return
            end
            if 1 > LuaGetCountEmptyInventory(0, -1) then
                CurPage = 3
                LuaSetCurPage(CurPage)
                CurString = 3
                SelectionList_CommonIndex = 2
                Button = 1
                LuaShowMenu(CurString, EventID, SelectionList_CommonIndex, Button, NpcHandlerNum)
                return
            end
            TEMPLATE_EXCHANGE_DeleteRequiredItem()
            TEMPLATE_EXCHANGE_GiveReward()
            LuaTerminateMenu()
            return
        end
        LuaTerminateMenu()
    end
end
