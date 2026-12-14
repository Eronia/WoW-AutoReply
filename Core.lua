-- 烦死了！：自动回复蹭帐篷私聊
local ADDON_NAME = "烦死了！"

-- 触发句列表（每项为去掉全部标点与空白后的纯文字），命中任一则自动回复
local TARGETS = {
    "大佬打扰一下请问可以蹭下帐篷吗",
    "打扰啦求拉进队蹭个帐篷坐满一分钟就退谢谢老哥",
    "你好可以让我蹭一下帐篷吗方便的话拉我进小队谢谢",
}
-- 自动回复内容
local REPLY = "使用费1G，支持邮寄"
-- 同一玩家的回复冷却（秒），避免短时间内被刷屏时反复回复
local COOLDOWN = 10
local lastReply = {}

--[[
    UTF-8 安全规范化：
    只保留汉字（U+4E00–U+9FFF）与 ASCII 字母数字，丢弃所有标点
    （含全角/半角）与空白字符，从而忽略标点全半角问题。
]]
local function Normalize(msg)
    if not msg then return "" end
    local out = {}
    local i, len = 1, #msg
    while i <= len do
        local b = msg:byte(i)
        local char, nxt
        if b < 0x80 then          -- 单字节 ASCII
            char = msg:sub(i, i); nxt = i + 1
        elseif b >= 0xF0 then     -- 4 字节
            char = msg:sub(i, i + 3); nxt = i + 4
        elseif b >= 0xE0 then     -- 3 字节（中文 / 全角标点等）
            char = msg:sub(i, i + 2); nxt = i + 3
        elseif b >= 0xC0 then     -- 2 字节
            char = msg:sub(i, i + 1); nxt = i + 2
        else                      -- 无效续字节，跳过
            i = i + 1
        end
        if char then
            if char:match("[%a%d]") then
                -- 保留字母数字
                out[#out + 1] = char
            elseif b >= 0xE0 and b <= 0xEF then
                local b2, b3 = msg:byte(i + 1), msg:byte(i + 2)
                local cp = (b - 0xE0) * 0x1000 + (b2 - 0x80) * 0x40 + (b3 - 0x80)
                -- 仅保留 CJK 基本汉字区
                if cp >= 0x4E00 and cp <= 0x9FFF then
                    out[#out + 1] = char
                end
            end
            i = nxt
        end
    end
    return table.concat(out)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_WHISPER")
frame:SetScript("OnEvent", function(self, event, text, sender)
    if event ~= "CHAT_MSG_WHISPER" or not text or not sender then return end

    local normalized = Normalize(text)
    for i = 1, #TARGETS do
        if normalized == TARGETS[i] then
            local now = GetTime()
            if not lastReply[sender] or (now - lastReply[sender]) >= COOLDOWN then
                lastReply[sender] = now
                SendChatMessage(REPLY, "WHISPER", nil, sender)
            end
            break
        end
    end
end)

print("|cff00e6ff" .. ADDON_NAME .. "|r 已加载：蹭帐篷私聊将自动回复。")
