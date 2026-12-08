function QEV_TEMPLATE_EVENT_001()
    EventID = 50001
    SetEventOne(EventID, "SN_QEV_TEMPLATE_EVENT_001", 1, 1, 0)
    SetEventTwo(2, "SN_TALK_QEV_TEMPLATE_EVENT_001_EXIT", "SN_TALK_COMMON_EXIT")
    NPC_COUNT = 1
    LuaInsertNpc(NPC_COUNT, "NPC_EVENT_CODE")
    InsertMenuStringList("NPC_EVENT_CODE", 5, "EVENT_MENUSTRING_GREETING", "SN_NPC_EVENT_CODE_QS", "EVENT_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_QEV_TEMPLATE_EVENT_001_01", "EVENT_MENUSTRING_NOT_ACHIEVED", "SN_TALK_QEV_TEMPLATE_EVENT_001_02", "EVENT_MENUSTRING_INVENTORY_FULL", "SN_TALK_QEV_TEMPLATE_EVENT_001_03", "EVENT_MENUSTRING_ACHIEVED", "SN_TALK_QEV_TEMPLATE_EVENT_001_04")
    CONVERSATION_SINGLE = 0
    LuaInsertFunctionStringList(1, "CONVERSATION_SINGLE", "TEMPLATE_EVENT_Conversation")
end

function TEMPLATE_EVENT_Conversation(EventID_Sub, CharName)
    CONVERSATION_START = 0
    CONVERSATION_RESPONSE = 2
    EventID = 50001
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
            if 0 < LuaGetCountEmptyInventory(0, -1) then
                -- add reward logic here
                LuaTerminateMenu()
                return
            else
                CurPage = 2
                SelectionList_CommonIndex = 1
                Button = 1
                LuaSetCurPage(CurPage)
                CurString = 3
                LuaShowMenu(CurString, EventID, SelectionList_CommonIndex, Button, NpcHandlerNum)
                return
            end
        end
        LuaTerminateMenu()
    end
end