-- Obstruction UI | client-side interface library | v1.0
-- No external images, no gameplay logic. Use as a ModuleScript.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local AssetService = game:GetService("AssetService")
local UI = { Version = "1.0.0" }
local rgb = Color3.fromRGB
local C = {
    window = rgb(31,31,35), header = rgb(34,34,38), panel = rgb(25,26,29),
    section = rgb(28,29,32), line = rgb(41,42,46), border = rgb(46,46,51),
    text = rgb(225,224,230), muted = rgb(126,125,135), icon = rgb(163,159,179),
    accent = rgb(189,176,218), active = rgb(69,65,83), off = rgb(44,45,49),
    knob = rgb(79,80,87), hover = rgb(40,40,46), warning = rgb(224,157,88),
}
local FONT = Font.fromEnum(Enum.Font.GothamMedium)
local BOLD = Font.fromEnum(Enum.Font.GothamBold)
local function new(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function frame(parent, props)
    props = props or {}; props.BorderSizePixel = 0
    if props.BackgroundTransparency == nil and props.BackgroundColor3 == nil then props.BackgroundTransparency = 1 end
    return new("Frame", parent, props)
end
local function round(o, n) return new("UICorner", o, {CornerRadius = UDim.new(0,n)}) end
local function stroke(o, color, thickness)
    return new("UIStroke", o, {Color=color, Thickness=thickness or 1, ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function text(parent, value, props)
    local p = {BackgroundTransparency=1, BorderSizePixel=0, Text=value, FontFace=FONT,
        TextSize=14, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}
    for k,v in pairs(props or {}) do p[k]=v end
    return new("TextLabel",parent,p)
end
local function button(parent, props)
    local p = {BackgroundTransparency=1, BorderSizePixel=0, Text="", AutoButtonColor=false, Selectable=true}
    for k,v in pairs(props or {}) do p[k]=v end
    return new("TextButton",parent,p)
end
local function tween(o, props, time)
    local t = TweenService:Create(o,TweenInfo.new(time or .14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    t:Play(); return t
end
local function call(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Obstruction] "..tostring(err)) end
end
local function layout(parent, direction, gap)
    return new("UIListLayout",parent,{FillDirection=direction,Padding=UDim.new(0,gap or 0),SortOrder=Enum.SortOrder.LayoutOrder})
end
local function config(o) return type(o)=="table" and o or {Name=tostring(o or "")} end
local function name(o, default) return o.Name or o.Title or default end
local ICONS = {
    flame = "AAAAAAAAAAAAAQAPDwABAAAAAAAAAAAAAAAAAAAAAAABARDX1g4BAQAAAAAAAAAAAAAAAAAAAAABABPv/1EABAAAAAAAAAAAAAAAAAAAAAAAAgCs/YEABAAAAAAAAAAAAAAAAAAAAAAAAwCg/okABAAAAAAAAAAAAAAAAAAAAAABAgbb/2UABAAAAAAAAAAAAAAAAAAAAAAFAHz/8hwAAgAAAAAAAAAAAAAAAAAAAAQAP/r/eAAGAAAAAAAAAAAAAAAAAAAAAwAn5v+5DREAAwAAAAAAAAAAAAAAAAACACHh/+8tzOI/AAQAAAAAAAAAAAAAAAECDtP//r0j///4YAAEAAAAAAAAAAAAAAMAof/2/69m/f///2MAAwAAAAAAAAAAAwA8/////fz6/5uf//w8AAMAAAAAAAAAAwCm/rC8//v/6xQAwv/RBwEAAAAAAAABAAri/0ge1f3iRAAAJPL/SQADAAAAAAACAB/4/ioACTEQAAIDALD+fwAEAAAAAAACAB74/igDAAAAAgAEALP+fwAEAAAAAAABAAfc/moACAQCAQYAOfX/RQADAAAAAAAABACI/+YuAAAAAAAk4f/CAwIAAAAAAAAAAQET3v/qdCgRIGTg/+YhAAIAAAAAAAAAAAIAKdX///3r9///4TMAAgAAAAAAAAAAAAACAA9/1v3//+CQGQADAAAAAAAAAAAAAAAAAgAABCY5LQsAAAIAAAAAAAAAAAAAAAAAAAEEAAAAAAAEAgAAAAAAAAAA",
    crosshair = "AAAAAAAAAAAAAQAQEAABAAAAAAAAAAAAAAAAAAAAAAABAQ/W1g8BAQAAAAAAAAAAAAAAAAAAAAAFAiP//yMCBQAAAAAAAAAAAAAAAAAAAQEAACv6+isAAAEBAAAAAAAAAAAAAAACAABOquP+/uOqTQAAAgAAAAAAAAAAAAIAFq/////9/f///7AWAAIAAAAAAAAAAgEV0v//oWj//2ih///SFQECAAAAAAAAAgCz/+1OAALb2wIATu3/swACAAAAAAEFAkz/+0sABgMKCgMGAEv7/0sCBQEAAQAAAK7+oAAGAAAQEQAABgCg/q0AAAABAAskK+b+ZgoDAGzu7m0AAwpn/uUrJAsAE9X8+//9+9oME/j///kTDNr7/f/7/NUTE9X8+//9+9oME/j///kTDNr7/f/7/NUTAAskK+X+ZwoDAGvt7WwAAwpn/uUrJAsAAQAAAK7+oAAGAAAQEAAABgCh/q0AAAABAAEFAkv/+0sABgMKCgMGAEv8/0sCBQEAAAAAAgCz/+1OAALb2wIAT+3/sgACAAAAAAAAAgEV0v//oWj//2ii///SFAECAAAAAAAAAAIAFa7////9/f///64WAAIAAAAAAAAAAAACAABNqeL+/uKpTQAAAgAAAAAAAAAAAAAAAQEAACv6+isAAAEBAAAAAAAAAAAAAAAAAAAFAyP//yMDBQAAAAAAAAAAAAAAAAAAAAABAQ/W1g8BAQAAAAAAAAAAAAAAAAAAAAAAAQAQEAABAAAAAAAAAAAA",
    visuals = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAcHAAAAAAAAAAAAAAAAAAAAAAAAAAIAUN7eUAACAAAAAAAAAAAAAAAAAAAAAQAJ5P//5AkAAQAAAAAAAAAAAAAAAAAAAQAJ5P//5AkAAQAAAAAAAAAAAAABAgAAAAIAUN7eTwACAAAAAAAAAAAAAAEAAAEAAAAAAAcHAAAAAAAAAAAAAAAAAwBWYAADAAAABAAAAgAAAAAAAAAAAAABAgni8xYCAgACAAACAAAAAAAAAAAAAAADAH///6kABAQAaloAAwAAAAAAAAAAAAIBJPb9+/9XAAAr/eYNAgEAAAAAAAAAAAMAsv/8/f3pEgPU/v+QAAMAAAAAAAAAAwBN//z///z/oJT/+/z8NQADAAAAAAABAgrb/v3////+///9//z/ygMDAQAAAAADAH7/+/7+/v7+/Pz+/v77/24AAwAAAAIAKPr///////////////////YjAAIAAAICovDr7+7u7u7u7u7u7u7v6/GfAQIAAAABFBAREBEREREREREREREQERAUAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    gear = "AAAAAAAAAAABAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAEADCQiIiQMAAEAAAAAAAAAAAAAAQMEAgEP1Pv7+/vUDwECBAMBAAAAAAAAAAAAAAJF///7+///RAIAAAAAAAAAAAECCpx+FwCL+74jI777jAAWfpwLAgEAAAMAiP//5Lf2/30AAH3/97ji//+IAAMAAwAo+P3r////yCEAACHI////7P34KAADAgGx/8Qdbp5KAAAbGwAAR55xHsT/sQECADz//GYAAAAAQMHy8sJBAAAAAGb8/zwAASDg/+tKBANC+//////8QgMESuv/4SABAgAgzf/ZAwHH/8I2NsL/xgED2f/OIQACAAQASv7ZABn1/jAAADD+9RgA2f5KAAQAAAQASv7ZABn1/jAAADH+9RgA2f5KAAQAAgAhzv/YAwHH/8I2NsP/xgED2f/OIAACASDh/+tKBANC+//////8QQMESuv/4CABADz//GYAAAAAP8Hy8sJBAAAAAGb8/zwAAgGx/8Qdbp5KAAAbGwAAR55xHsT/sgECAwAo+P3r////yCEAACHI////6/34KAADAAMAiP//47f2/30AAH3/97jj//+JAAMAAAECCpx+FwCL+74jI777jAAXfpwLAgEAAAAAAAAAAAJF///7+///RAIAAAAAAAAAAAAAAQMEAgEP1Pv7+/vUDwECBAMBAAAAAAAAAAAAAAEADCQiIiQMAAEAAAAAAAAAAAAAAAAAAAABAAAAAAAAAQAAAAAAAAAA",
    menu = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQICAgICAgICAgICAgICAgIBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAQER2fz6+/v7+/v7+/v7+/v7+vzZEQEBAAEACiQjIyMjIyMjIyMjIyMjIyQKAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQICAgICAgICAgICAgICAgIBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    players = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAAAAAAAAAAAAQMAAAMBAAAAAAAAAAAAAAAAAAAAAAAAAAAKCgAAAAAAAAAAAAAAAAAAAQQEAQEBBo3i4o4GAQEBBAQBAAAAAAABAAAAAAQAjv////+NAAQAAAAAAQAAAAEAFG5uFQAL6Pz8/PznCwAVbm4UAAEAAQEX2v//2xUJ6fz8/PzoCRbb///aFwEBBABx//f3/3MAkf////+RAHT/9/f/cQAEBABx//f3/3EACIzj440IAHH/9/f/cQAEAgEX3f//3BcCBAAGBgAEAhfc///cFwECAAEAB1xbBgAAAAAMDAAAAAAGW1wHAAEAAQAAQXNyRgAJc8fr68dzCQBGcXNAAAABAgWl////ahvP////////zhtr////pQUCAHz/+P5hANP/+f3+/v35/9IAYv73/3sACOH//7QAdv/6////////+f90ALX//+AIEtzu7DMCzv38/////////P3NAjTs7twSAQ8REAAN6f79/v7+/v7+/f7oDQAQEQ8BAAAAAAES8v/////////////yEgEAAAAAAAEBAgAQ3u7u7u7u7u7u7u7eEAACAQEAAAAAAAABDxEQEREREREREBEPAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    radar = "AAAAAAAAAAAAAAEAAAABBAIAAAAAAAAAAAAAAAAAAAAAAQALIQ8AAAADAAAAAAAAAAAAAAAAAAABARLb++m/dhwAAQEAAAAAAAAAAAAAAAABARLb/////+p2AAABAAAAAAAAAAAAAAAAAAAHIT+E2///rwkBAQAAAAAAAAAAAAAAAAAIFgAACIX9/7ABAwAAAAAAAAAAAAABARLb+dmPFgBh+/91AAMAAAAAAAEAAAABARLb////4TkAhv/vGQACAAAAAAACAAAAAAAHKmrh/+YZCd3/dwAEAAAAAQ8AAgEAAgAMBgAk4f+QAIP+wQACAAEADOaFAAMFACne3RgAZ/zdAT7+6Q4AAAEABNz/fgAAK+P/4xMCLP//FiH//yIAAAADAKz8/3kq5f/jKQABD9rbDAvb2w8BAAAEAF7/+//y/+UrAAMBAA8PAAAPDwABAAABAQzg/fv/7iUABAAAAAAAAAAAAAAAAAAAAwBe//n7+WEABAAAAAEBAAABAQAAAAAAAQEK1f/6/f08AAMAAAAAAAAAAAAAAAAAAAEBD5T///viGAACAAAAAAAAAAAAAAAAAAABAABc3P//zAkCAQAAAAAAAAAAAAAAAAAAAQIADF2n34QBAwAAAAAAAAAAAAAAAAAAAAADAAAAAhUBAAAAAAAAAAAAAAAAAAAAAAAAAQQDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    more = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEAAAAAAAABAQAAAAAAAAEBAAAAAAACAAACAAAAAAIAAAIAAAAAAgAAAgAAAAAABwcAAAAAAAAHBwAAAAAAAAcHAAAAAgBR3t5QAAICAFDe3lAAAgIAUN7eUAACAAnm///kCQEBCeT//+QJAQEJ5P//5QgAAAnl///kCQEBCeT//+QJAQEJ5P//5QgAAgBQ3t5PAAICAFDe3k8AAgIAUN7eUAACAAAABwcAAAAAAAAHBwAAAAAAAAcHAAAAAAACAAACAAAAAAIAAAIAAAAAAgAAAgAAAAAAAQEAAAAAAAABAQAAAAAAAAEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    keyboard = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQICAgICAgICAgICAgICAgIBAAAAAAECAAAAAAAAAAAAAAAAAAAAAAAAAgEAAAAAGCQjIyMjIyMjIyMjIyMjIyQXAAAAARKp8Pv7+/v7+/v7+/v7+/v7+/runwsCAKj///v9/fv7/P37+/z9+/v8/fv//5oAGfL8YiIiHyQjIR4kIyIdJCMiHyNs/PAXJ/f8GgAHCgAAAQ4AAAARAAAAFQAZ/PcnJvf+Ig3h7h8DzfQwArf4RQKh+k8X//cmJvf+IAvg7R0BzPQuALb3QwCg+k4V//cmJvf8JAAMDQAABhEAAAMTAAABFwAk/PcmJvf8JAAMDQAABhEAAAMTAAABFwAk/PcmJvf+IAvg7R4DzvYwArj5RQGg+k4V//cmJvf+IAvf7RoAw+omAK3uOgCg+E4V//cmJvf8JAAQDwckLDkeIyg8HwoAHgAk/PcmJvf8JQIADtz++fj+/fv1/tsSAAMl/PcmJ/f8GQAACtH08vXz8/Tz9NEKAAAZ/PcnF/D8bCImIS5HRkdHR0dGRy4hJyJk/PEZAJr///v7/Pjz8/Pz8/Pz8/j8+/v//6cAAguf7vr7+/z9/f39/f39/fz7+/vwqBIBAAAAFyQjIyMjIyMjIyMjIyMjIyQYAAAAAAECAAAAAAAAAAAAAAAAAAAAAAAAAgEAAAAAAQICAgICAgICAgICAgICAgIBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    warning = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAwBUVAADAAAAAAAAAAAAAAAAAAAAAAABAgfi4wcCAQAAAAAAAAAAAAAAAAAAAAADAHf//3gAAwAAAAAAAAAAAAAAAAAAAAIBHfH9/fAdAQIAAAAAAAAAAAAAAAAAAAMApf/s7P+lAAMAAAAAAAAAAAAAAAAAAwA8/u0lJe3+PAADAAAAAAAAAAAAAAABAwTK/9YAANb/ygQDAQAAAAAAAAAAAAAEAGn//NwGBtz8/2gAAwAAAAAAAAAAAAICFer9/dwEBNz9/eoVAgIAAAAAAAAAAAMAl//5/9wGBtz/+f+WAAMAAAAAAAAAAwAy+/z7/9oAANr/+/z7MgADAAAAAAAAAwDB//z+/vApKvD+/vz/wQADAAAAAAADAFr//P///v/j3//+///8/1oAAwAAAAECDeL+/f/+/+4mFuH//f/9/uIOAgEAAAMAhv/6/v78/OwfEN/8+/7++v+GAAMAAwAr+//////////28v/////////7KwADAwKk8Ovv7u7u7u7u7u7u7u7u7+vwpAIDAAEUEBEQEREREBEPDxEQEREREBEQFAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    close = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAIAAAAAAAAAAAIAAAAAAAAAAAAAAQAODgACAAAAAAAAAgAODgABAAAAAAABABHb3SkABAAAAAAEACnd2hEAAQAAAAABARHj/+IqAAQAAAQAKuP/4xEBAQAAAAAAAgAp4v/jKwAEAwAq4//jKgACAAAAAAAAAAIAKuP/5CsAACrj/+QrAAMAAAAAAAAAAAAEACrj/+QjIuP/5CsABAAAAAAAAAAAAAAABAAq5f/g4P/lKwAEAAAAAAAAAAAAAAAAAAMAI9z//9wkAAQAAAAAAAAAAAAAAAAAAAMAJNz//90kAAQAAAAAAAAAAAAAAAAABAAq5f/g4P/lKwAEAAAAAAAAAAAAAAAEACrj/+QjIuP/5CsABAAAAAAAAAAAAAIAKuP/5CsAACrj/+QrAAMAAAAAAAAAAgAp4//jKwAEAwAq4//jKgACAAAAAAABARHj/+IqAAQAAAQAKuP/4xEBAQAAAAABABHb3SkABAAAAAAEACnd2hEAAQAAAAAAAQAODgACAAAAAAAAAgAODgABAAAAAAAAAAAAAAIAAAAAAAAAAAIAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    chevron = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAIAAAAAAAAAAAIAAAAAAAAAAAAAAQAODgACAAAAAAAAAgAODgABAAAAAAABABHb3SkABAAAAAAEACnd2hEAAQAAAAABARHj/+IqAAQAAAQAKuP/4xEBAQAAAAAAAgAp4v/jKwAEAwAq4//jKgACAAAAAAAAAAIAKuP/5CsAACrj/+QrAAMAAAAAAAAAAAAEACrj/+QjIuP/5CsABAAAAAAAAAAAAAAABAAq4//f3v/jKwAEAAAAAAAAAAAAAAAAAAQAKuP//+MrAAQAAAAAAAAAAAAAAAAAAAAEACnd3SsABAAAAAAAAAAAAAAAAAAAAAAAAgAODgACAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    flag = "AAAAAQAAAAAAAAAEAgAAAAAAAAEBAAAAAAABAA4PEjo8HwAAAAMDAQECAwAAAAAAAAEBD9bn5///98VxGwAAAAAAAA8PAAEAAAIAJv///+vn////7J1LGg0hbeXVDwEBAAIAI/j8aBMPNoTb////8uT4////JgACAAIAI/v7FwAAAAAMV63n////4/v5JAACAAIAI/v7JgEDAgQAAAASM0EtLfr7IwACAAIAI/v7IwACAAABAwIAAAAAIPv7IwACAAIAI/v7IwACAAAAAAABAwUCJPv7IwACAAIAI/v7JAMFAgAAAAAAAAIAI/v7IwACAAIAI/v7HgAAAAAEAQAAAAIAI/v7IwACAAIAI/v5ODk/HwAAAAMDAQMCJvv7IwACAAIAJPv98P//9sRwGwAAAAAAFfv6IwACAAIAJPn//+zn////7J1LGg4gefr/JgACAAIAI/n9aBMPNoTb////8uT3///XDwEBAAIAI/v7FwAAAAAMV63n////24cVAAEAAAIAI/v7JgEDAgQAAAASMz8vCQAAAQAAAAIAI/v7IwACAAABAwIAAAAAAAMBAAAAAAIAI/v7IwACAAAAAAABAwMCAQAAAAAAAAIAI/n5IwACAAAAAAAAAAAAAAAAAAAAAAIAJf//JQACAAAAAAAAAAAAAAAAAAAAAAEBD9raDwEBAAAAAAAAAAAAAAAAAAAAAAABAA4OAAEAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAQAAAAAAAAAAAAAAAAAAAAAA",
    check = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIADg4AAQAAAAAAAAAAAAAAAAAAAAAABAAp3doRAAEAAAAAAAAAAAAAAAAAAAAEACrj/+MRAQEAAAAAAAAAAAAAAAAAAAQAKuP/4yoAAgAAAAAAAAEBAAAAAAAABAAq4//kKwADAAAAAAAAAAAAAgAAAAAEACrj/+QrAAQAAAAAAAABAA4OAAIAAAQAKuP/4ysABAAAAAAAAAEAEdvdKQADAwAq4//jKgAEAAAAAAAAAAEBEeP/4ioAACrj/+MqAAQAAAAAAAAAAAACACni/+QjIuP/5CsABAAAAAAAAAAAAAAAAgAq4//f3v/kKwAEAAAAAAAAAAAAAAAAAAQAKuP//+MrAAQAAAAAAAAAAAAAAAAAAAAEACnd3SsABAAAAAAAAAAAAAAAAAAAAAAAAgAODgACAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
}
-- Icons are 24x24 antialiased alpha masks, encoded in base64.
-- Native EditableImage when available; otherwise render the same mask with local Frames.
local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local map = {}
for i=1,#alphabet do map[alphabet:sub(i,i)]=i-1 end
local function decode(s)
    local output, acc, bits = {},0,0
    for i=1,#s do
        local n=map[s:sub(i,i)]
        if n then
            acc=acc*64+n; bits=bits+6
            if bits>=8 then
                bits=bits-8; local pow=2^bits
                output[#output+1]=math.floor(acc/pow); acc=acc%pow
            end
        end
    end
    return output
end
local masks = {}
local function icon(win,parent,id,size,color,pos)
    local key=ICONS[id] and id or "more"
    local mask=masks[key] or decode(ICONS[key]); masks[key]=mask
    local holder=frame(parent,{Size=UDim2.fromOffset(size,size),Position=pos or UDim2.new(),Active=false})
    local img=win.images[key]
    if img==nil and win.editable then
        local ok,result=pcall(function()
            local e=AssetService:CreateEditableImage({Size=Vector2.new(24,24)})
            if not e then return false end
            local b=buffer.create(24*24*4)
            for i=1,576 do
                local at=(i-1)*4
                buffer.writeu8(b,at,255); buffer.writeu8(b,at+1,255); buffer.writeu8(b,at+2,255)
                buffer.writeu8(b,at+3,mask[i])
            end
            e:WritePixelsBuffer(Vector2.zero,Vector2.new(24,24),b)
            return e
        end)
        if ok and result then img=result; win.images[key]=img else win.editable=false end
    end
    if img then
        local label=new("ImageLabel",holder,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ImageColor3=color})
        local ok=pcall(function() label.ImageContent=Content.fromObject(img) end)
        if ok then return holder,function(c) label.ImageColor3=c end end
        label:Destroy()
    end
    local pixels={}
    for y=0,23 do
        local x=0
        while x<24 do
            local a=math.floor((mask[y*24+x+1] or 0)/32+.5)*32
            a=math.min(a,255)
            local first=x; x=x+1
            while x<24 and math.min(255,math.floor((mask[y*24+x+1] or 0)/32+.5)*32)==a do x=x+1 end
            if a>0 then
                pixels[#pixels+1]=frame(holder,{Position=UDim2.fromScale(first/24,y/24),Size=UDim2.fromScale((x-first)/24,1/24),BackgroundColor3=color,BackgroundTransparency=1-a/255})
            end
        end
    end
    return holder,function(c) for _,p in ipairs(pixels) do p.BackgroundColor3=c end end
end
local Window,Tab,Section={},{},{}
Window.__index=Window; Tab.__index=Tab; Section.__index=Section
function Window:_connect(signal,fn)
    local c=signal:Connect(fn); table.insert(self.connections,c); return c
end
function Window:SetVisible(v)
    if self.dead then return end
    self.Visible=not not v
    self.Gui.Enabled=self.Visible
    if not v then self.drag=nil; self.pointer=nil end
end
function Window:Toggle() self:SetVisible(not self.Visible) end
function Window:Destroy()
    if self.dead then return end
    self.dead=true
    for _,c in ipairs(self.connections) do c:Disconnect() end
    self.Gui:Destroy()
    for _,e in pairs(self.images) do e:Destroy() end
end
function Window:_clamp(pos)
    local viewport=self.root.AbsoluteSize
    local sz=self.main.AbsoluteSize
    return Vector2.new(math.clamp(pos.X,0,math.max(0,viewport.X-sz.X)),math.clamp(pos.Y,0,math.max(0,viewport.Y-sz.Y)))
end
function Window:_place(pos)
    pos=self:_clamp(pos); self.main.Position=UDim2.fromOffset(pos.X,pos.Y)
end
function Window:_resize(center)
    local view=self.root.AbsoluteSize
    if view.X<=0 or view.Y<=0 then return end
    self.scale.Scale=math.min(1, math.max(.1,(view.X-24)/self.width),math.max(.1,(view.Y-24)/self.height))
    local size=Vector2.new(self.width,self.height)*self.scale.Scale
    if center then
        self.main.Position=UDim2.fromOffset(math.max(0,(view.X-size.X)/2),math.max(0,(view.Y-size.Y)/2))
    else
        self.main.Position=UDim2.fromOffset(math.clamp(self.main.Position.X.Offset,0,math.max(0,view.X-size.X)),math.clamp(self.main.Position.Y.Offset,0,math.max(0,view.Y-size.Y)))
    end
end
function UI:CreateWindow(opts)
    opts=config(opts)
    local win=setmetatable({connections={},images={},editable=opts.EditableImages~=false, tabs={},Visible=true,
        width=opts.Width or 800,height=opts.Height or 600,Keybind=opts.Keybind or Enum.KeyCode.RightShift},Window)
    local parent=opts.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
    win.Gui=new("ScreenGui",parent,{Name=opts.Id or "ObstructionUI",ResetOnSpawn=false,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=50})
    win.root=frame(win.Gui,{Size=UDim2.fromScale(1,1)})
    local main=frame(win.root,{Size=UDim2.fromOffset(win.width,win.height),BackgroundColor3=C.window,Active=true})
    win.main=main; round(main,9); stroke(main,C.border); win.scale=new("UIScale",main,{Scale=1})
    new("UIGradient",main,{Rotation=90,Color=ColorSequence.new(rgb(36,35,39),rgb(29,29,32))})
    local top=frame(main,{Size=UDim2.new(1,0,0,58),BackgroundColor3=C.header}); round(top,9)
    frame(top,{Position=UDim2.new(0,0,1,-9),Size=UDim2.new(1,0,0,9),BackgroundColor3=C.header})
    frame(top,{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=C.line})
    local drag=button(top,{Size=UDim2.fromOffset(195,58),Active=true})
    icon(win,drag,opts.Icon or "flame",26,C.accent,UDim2.fromOffset(16,16))
    text(drag,name(opts,"obstruction"),{Position=UDim2.fromOffset(48,0),Size=UDim2.new(1,-52,1,0),TextSize=19,FontFace=BOLD,TextColor3=C.accent})
    local nav=new("ScrollingFrame",top,{Position=UDim2.fromOffset(198,9),Size=UDim2.new(1,-240,0,40),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new()})
    layout(nav,Enum.FillDirection.Horizontal,5); win.nav=nav
    local close=button(top,{Position=UDim2.new(1,-36,0,11),Size=UDim2.fromOffset(27,36)})
    icon(win,close,"close",17,C.muted,UDim2.fromOffset(5,9)); close.Activated:Connect(function() win:SetVisible(false) end)
    win.pages=frame(main,{Position=UDim2.fromOffset(14,72),Size=UDim2.new(1,-28,1,-86)})
    local function startDrag(input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        win.drag={input=input,start=Vector2.new(input.Position.X,input.Position.Y),origin=Vector2.new(main.Position.X.Offset,main.Position.Y.Offset)}
    end
    drag.InputBegan:Connect(startDrag)
    top.InputBegan:Connect(startDrag)
    win:_connect(UIS.InputChanged,function(input)
        local d=win.drag
        if d and (input==d.input or (d.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            win:_place(d.origin+Vector2.new(input.Position.X,input.Position.Y)-d.start)
        end
        local p=win.pointer
        if p and (input==p.input or (p.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then p.update(input) end
    end)
    win:_connect(UIS.InputEnded,function(input)
        if win.drag and input==win.drag.input then win.drag=nil end
        if win.pointer and input==win.pointer.input then win.pointer=nil end
    end)
    win:_connect(UIS.InputBegan,function(input,processed)
        if processed or UIS:GetFocusedTextBox() then return end
        if input.KeyCode==win.Keybind or (opts.BothShifts~=false and win.Keybind==Enum.KeyCode.RightShift and input.KeyCode==Enum.KeyCode.LeftShift) then win:Toggle() end
    end)
    win:_connect(win.root:GetPropertyChangedSignal("AbsoluteSize"),function() win:_resize(false) end)
    task.defer(function() if not win.dead then win:_resize(true) end end)
    return win
end
function Window:SelectTab(target)
    for _,t in ipairs(self.tabs) do
        local active=t==target or t.Name==target
        t.page.Visible=active
        tween(t.btn,{BackgroundTransparency=active and 0 or 1})
        tween(t.label,{TextColor3=active and C.text or C.muted})
        t.tint(active and C.accent or C.icon)
        if active then self.ActiveTab=t end
    end
end
function Window:CreateTab(opts, iconName)
    opts=config(opts)
    local t=setmetatable({window=self,Name=name(opts,"Tab"),columns={}},Tab)
    local width=math.max(82, #t.Name*8+36)
    t.btn=button(self.nav,{Size=UDim2.fromOffset(width,39),BackgroundColor3=C.hover,BackgroundTransparency=1,LayoutOrder=#self.tabs+1}); round(t.btn,6)
    local _,tint=icon(self,t.btn,opts.Icon or iconName or "more",18,C.icon,UDim2.fromOffset(8,10)); t.tint=tint
    t.label=text(t.btn,t.Name,{Position=UDim2.fromOffset(32,0),Size=UDim2.new(1,-35,1,0),TextColor3=C.muted,TextSize=14})
    t.page=frame(self.pages,{Size=UDim2.fromScale(1,1),Visible=false})
    for i=1,2 do
        local col=new("ScrollingFrame",t.page,{Position=UDim2.new((i-1)*.5,(i==2 and 7 or 0),0,0),Size=UDim2.new(.5,-7,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=C.active,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y})
        layout(col,Enum.FillDirection.Vertical,12); t.columns[i]=col
    end
    table.insert(self.tabs,t)
    t.btn.Activated:Connect(function() self:SelectTab(t) end)
    if not self.ActiveTab then self:SelectTab(t) end
    return t
end
function Tab:CreateSection(opts, side, iconName)
    opts=config(opts)
    local col=self.columns[((opts.Side or side)=="Right" or (opts.Side or side)==2) and 2 or 1]
    local s=setmetatable({window=self.window,count=0},Section)
    local panel=frame(col,{Size=UDim2.new(1,-3,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=C.panel,LayoutOrder=#col:GetChildren()}); round(panel,7); stroke(panel,C.border)
    layout(panel,Enum.FillDirection.Vertical,0)
    local title=frame(panel,{Size=UDim2.new(1,0,0,43),BackgroundColor3=C.section,LayoutOrder=0}); round(title,7)
    frame(title,{Position=UDim2.new(0,0,1,-7),Size=UDim2.new(1,0,0,7),BackgroundColor3=C.section})
    icon(self.window,title,opts.Icon or iconName or "more",18,C.accent,UDim2.fromOffset(13,12))
    text(title,name(opts,"Section"),{Position=UDim2.fromOffset(40,0),Size=UDim2.new(1,-50,1,0),FontFace=BOLD,TextSize=14})
    frame(title,{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundColor3=C.line})
    s.panel=panel; return s
end
function Section:_row(opts,height,reserve)
    self.count=self.count+1
    local row=frame(self.panel,{Size=UDim2.new(1,0,0,height or 38),LayoutOrder=self.count})
    local left=14
    if opts.Warning then icon(self.window,row,"warning",14,C.warning,UDim2.fromOffset(13,math.floor(((height or 38)-14)/2))); left=33 end
    local label=text(row,name(opts,"Control"),{Position=UDim2.fromOffset(left,0),Size=UDim2.new(1,-left-(reserve or 64),1,0)})
    frame(row,{Position=UDim2.new(0,13,1,-1),Size=UDim2.new(1,-26,0,1),BackgroundColor3=C.line,BackgroundTransparency=.35})
    return row,label
end
function Section:CreateToggle(opts)
    opts=config(opts)
    local row,label=self:_row(opts,38,opts.KeyHint and 91 or 60)
    if opts.KeyHint then icon(self.window,row,"keyboard",15,C.muted,UDim2.new(1,-72,0,12)) end
    local track=frame(row,{Position=UDim2.new(1,-50,.5,-9),Size=UDim2.fromOffset(35,18),BackgroundColor3=C.off}); round(track,9)
    local border=stroke(track,rgb(59,59,65)); local dot=frame(track,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(12,12),BackgroundColor3=C.knob}); round(dot,6)
    local hit=button(row,{Size=UDim2.fromScale(1,1)})
    local control={Value=false}
    function control:Set(v,silent,instant)
        self.Value=not not v
        local on=self.Value
        local p={BackgroundColor3=on and C.active or C.off}
        local q={Position=UDim2.fromOffset(on and 20 or 3,3),BackgroundColor3=on and C.accent or C.knob}
        if instant then for k,x in pairs(p) do track[k]=x end; for k,x in pairs(q) do dot[k]=x end else tween(track,p); tween(dot,q) end
        border.Color=on and rgb(91,85,110) or rgb(53,54,59)
        label.TextColor3=(on or opts.DimWhenOff==false) and C.text or C.muted
        if not silent then call(opts.Callback,on) end
    end
    function control:Get() return self.Value end
    hit.Activated:Connect(function() control:Set(not control.Value) end)
    control:Set(opts.Default==true,true,true); return control
end
function Section:CreateSlider(opts)
    opts=config(opts)
    local min,max=opts.Min or 0,opts.Max or 10
    assert(max>min,"Slider Max must be greater than Min")
    local step=opts.Step or opts.Increment or .1; assert(step>0,"Slider Step must be positive")
    local decimals=opts.Decimals
    if decimals==nil then decimals=0; while decimals<6 and math.abs(step*10^decimals-math.round(step*10^decimals))>1e-6 do decimals=decimals+1 end end
    local row=self:_row(opts,52,105)
    local readout=text(row,"",{Position=UDim2.new(1,-108,0,0),Size=UDim2.fromOffset(48,52),TextXAlignment=Enum.TextXAlignment.Right,TextColor3=C.muted})
    local dial=frame(row,{Position=UDim2.new(1,-55,.5,-20),Size=UDim2.fromOffset(40,40)})
    local segments={}; local startAngle=135; local sweep=270; local n=36
    for i=1,n do
        local a=math.rad(startAngle+(i-1)/(n-1)*sweep)
        local seg=frame(dial,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(20+16*math.cos(a),20+16*math.sin(a)),Size=UDim2.fromOffset(2.6,4),Rotation=math.deg(a)+90,BackgroundColor3=C.off}); round(seg,1)
        segments[i]=seg
    end
    local inner=frame(dial,{Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(24,24),BackgroundColor3=C.window}); round(inner,12); stroke(inner,C.border)
    local mark=frame(inner,{Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(8,2),BackgroundColor3=C.muted}); round(mark,1)
    local dot=frame(dial,{Size=UDim2.fromOffset(5,5),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.accent}); round(dot,3)
    local hit=button(dial,{Size=UDim2.fromScale(1,1)})
    local control={Value=min}
    function control:Set(v,silent)
        local raw=math.clamp(tonumber(v) or min,min,max)
        v=math.clamp(min+math.round((raw-min)/step)*step,min,max)
        if raw==max then v=max end
        local changed=self.Value~=v; self.Value=v
        local f=(v-min)/(max-min)
        for i,seg in ipairs(segments) do seg.BackgroundColor3=((i-1)/(n-1)<=f) and C.accent or C.off end
        local a=math.rad(startAngle+f*sweep)
        dot.Position=UDim2.fromOffset(20+16*math.cos(a),20+16*math.sin(a))
        readout.Text=string.format("%."..decimals.."f",v)..(opts.Suffix or "")
        if changed and not silent then call(opts.Callback,v) end
    end
    function control:Get() return self.Value end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local y=input.Position.Y; local initial=control.Value
        self.window.pointer={input=input,update=function(p)
            control:Set(initial+(y-p.Position.Y)*(max-min)/(100*self.window.scale.Scale))
        end}
    end)
    hit.InputChanged:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseWheel then control:Set(control.Value+input.Position.Z*step) end
    end)
    control:Set(opts.Default or min,true); return control
end
Section.CreateKnob=Section.CreateSlider
function Section:CreateButton(opts)
    opts=config(opts)
    local row=self:_row(opts,40,100)
    local b=button(row,{Position=UDim2.new(1,-94,.5,-13),Size=UDim2.fromOffset(79,26),BackgroundColor3=C.active,BackgroundTransparency=0}); round(b,5); stroke(b,C.border)
    text(b,opts.ButtonText or "Run",{Size=UDim2.fromScale(1,1),TextSize=12,TextXAlignment=Enum.TextXAlignment.Center})
    b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=rgb(85,79,103)}) end)
    b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=C.active}) end)
    b.Activated:Connect(function() call(opts.Callback) end)
    return b
end
function Section:CreateLabel(opts)
    opts=config(opts); local _,label=self:_row(opts,34,12); label.TextColor3=C.muted
    return {Set=function(_,v) label.Text=tostring(v) end}
end
function Section:CreateTextbox(opts)
    opts=config(opts); local row=self:_row(opts,42,150)
    local b=new("TextBox",row,{Position=UDim2.new(1,-145,.5,-13),Size=UDim2.fromOffset(130,26),BackgroundColor3=C.off,BorderSizePixel=0,Text=tostring(opts.Default or ""),PlaceholderText=opts.Placeholder or "Type here",PlaceholderColor3=C.muted,TextColor3=C.text,FontFace=FONT,TextSize=12,ClearTextOnFocus=false}); round(b,5); stroke(b,C.border)
    local control={}
    function control:Get() return b.Text end
    function control:Set(v,silent) b.Text=tostring(v); if not silent then call(opts.Callback,b.Text) end end
    b.FocusLost:Connect(function() call(opts.Callback,b.Text) end)
    return control
end
function Section:CreateDropdown(opts)
    opts=config(opts); local values=opts.Options or opts.Values or {}; local row=self:_row(opts,42,145)
    local holder=frame(row,{Position=UDim2.new(1,-140,0,8),Size=UDim2.fromOffset(125,26),BackgroundColor3=C.off,ClipsDescendants=true}); round(holder,5); stroke(holder,C.border)
    local b=button(holder,{Size=UDim2.fromOffset(125,26)})
    local label=text(b,"Select",{Position=UDim2.fromOffset(8,0),Size=UDim2.new(1,-30,1,0),TextSize=12})
    icon(self.window,b,"chevron",14,C.muted,UDim2.fromOffset(105,6))
    local control={Value=nil,Open=false}
    function control:Set(v,silent)
        if not table.find(values,v) then return end
        self.Value=v; label.Text=tostring(v); if not silent then call(opts.Callback,v) end
    end
    function control:Get() return self.Value end
    local function setOpen(v)
        control.Open=v
        local extra=v and #values*26 or 0
        holder.Size=UDim2.fromOffset(125,26+extra)
        row.Size=UDim2.new(1,0,0,42+extra)
    end
    b.Activated:Connect(function() setOpen(not control.Open) end)
    for i,v in ipairs(values) do
        local opt=button(holder,{Position=UDim2.fromOffset(0,i*26),Size=UDim2.fromOffset(125,26),BackgroundColor3=C.off})
        text(opt,tostring(v),{Position=UDim2.fromOffset(8,0),Size=UDim2.new(1,-12,1,0),TextSize=12})
        opt.MouseEnter:Connect(function() opt.BackgroundTransparency=0; opt.BackgroundColor3=C.active end)
        opt.MouseLeave:Connect(function() opt.BackgroundTransparency=1 end)
        opt.Activated:Connect(function() control:Set(v); setOpen(false) end)
    end
    if opts.Default~=nil then control:Set(opts.Default,true) elseif values[1]~=nil then control:Set(values[1],true) end
    return control
end
return UI
