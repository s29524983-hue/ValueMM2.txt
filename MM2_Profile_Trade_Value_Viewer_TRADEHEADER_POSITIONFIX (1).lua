-- MM2 Profile Value Viewer (local display only)
-- Adds value labels to visible weapon cards in another player's profile.
-- Adds overall total beside "username's Weapons" and section totals for
-- Christmas / Halloween when the Holiday tab is open.
-- No remotes, webhooks, inventory scraping outside the visible UI, or trade actions.

local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Full profile scans are expensive; do not run them on Heartbeat.
local REFRESH_INTERVAL = 1.5
local CARD_LABEL_NAME = "MM2_ProfileValueLabel"
local HEADER_LABEL_NAME = "MM2_ProfileTotalValue"
local SECTION_LABEL_NAME = "MM2_ProfileSectionValue"
local GOLD = Color3.fromRGB(255, 211, 93)
local WHITE = Color3.fromRGB(255, 255, 255)

-- MM2 item-name rarity band colors. Common / Uncommon / Rare are visible,
-- but intentionally excluded from the totals as requested.
local RARITY_COLORS = {
    Common = Color3.fromRGB(106, 106, 106),
    Uncommon = Color3.fromRGB(0, 199, 3),
    Rare = Color3.fromRGB(1, 254, 255),
    Legendary = Color3.fromRGB(219, 1, 6),
    Godly = Color3.fromRGB(250, 3, 176),
    Ancient = Color3.fromRGB(89, 15, 221),
    Unique = Color3.fromRGB(240, 140, 0),
    Vintage = Color3.fromRGB(217, 191, 0),
}
local EXCLUDED_RARITIES = {Common = true, Uncommon = true, Rare = true}

local PRICES = {
    ["Gingerscope"] = 16250,
    ["Traveler's Axe"] = 6600,
    ["Celestial"] = 2175,
    ["Vampire's Axe"] = 1000,
    ["Emberbow"] = 525,
    ["Emberscythe"] = 525,
    ["Harvester"] = 340,
    ["Icepiercer"] = 250,
    ["Icebreaker"] = 65,
    ["Batwing"] = 40,
    ["Elderwood Scythe"] = 35,
    ["Swirly Axe"] = 35,
    ["Hallow Scythe"] = 30,
    ["Logchopper"] = 17,
    ["Icewing"] = 13,
    ["Traveler's Gun"] = 4300,
    ["Evergun"] = 3750,
    ["Evergreen"] = 3200,
    ["Constellation"] = 2650,
    ["Turkey"] = 1950,
    ["Alienbeam"] = 1875,
    ["Raygun"] = 1850,
    ["Vampire's Gun"] = 1675,
    ["Darkshot"] = 1450,
    ["Darksword"] = 1425,
    ["Blossom"] = 1160,
    ["Sakura"] = 1150,
    ["Snowcannon"] = 900,
    ["Bauble"] = 850,
    ["Sunrise"] = 800,
    ["Sunset"] = 650,
    ["Soul"] = 480,
    ["Spirit"] = 470,
    ["Rainbow Gun"] = 405,
    ["Flora"] = 400,
    ["Rainbow"] = 400,
    ["Xenoknife"] = 400,
    ["Xenoshot"] = 400,
    ["Bloom"] = 395,
    ["Heart Wand"] = 340,
    ["Blizzard"] = 250,
    ["Snowstorm"] = 250,
    ["Flowerwood Gun"] = 240,
    ["Ocean"] = 240,
    ["Flowerwood"] = 235,
    ["Waves"] = 235,
    ["Snow Dagger"] = 165,
    ["Bat"] = 165,
    ["Treat"] = 160,
    ["Sweet"] = 155,
    ["Borealis"] = 130,
    ["Icecream"] = 130,
    ["Watergun"] = 130,
    ["Embersickle"] = 125,
    ["Australis"] = 125,
    ["Immortal"] = 120,
    ["Mortal"] = 120,
    ["Candy"] = 110,
    ["Pearlshine"] = 80,
    ["Pearl"] = 75,
    ["Beachy"] = 65,
    ["Heartblade"] = 65,
    ["Ornament"] = 65,
    ["Sands"] = 65,
    ["Red Luger"] = 35,
    ["Darkbringer"] = 32,
    ["Elderwood Revolver"] = 32,
    ["Iceblaster"] = 32,
    ["Lightbringer"] = 32,
    ["Phantom"] = 32,
    ["Spectre"] = 32,
    ["Candleflame"] = 30,
    ["Elderwood Blade"] = 30,
    ["Makeshift"] = 30,
    ["Sugar"] = 30,
    ["Green Luger"] = 23,
    ["Amerilaser"] = 22,
    ["Laser"] = 22,
    ["Hallowgun"] = 20,
    ["Luger"] = 20,
    ["Nightblade"] = 20,
    ["Shark"] = 20,
    ["Icebeam"] = 18,
    ["Plasmabeam"] = 18,
    ["Swirly Gun"] = 18,
    ["Battleaxe II"] = 17,
    ["Blaster"] = 17,
    ["Ginger Luger"] = 17,
    ["Pixel"] = 17,
    ["Gemstone"] = 15,
    ["Iceflake"] = 15,
    ["Old Glory"] = 15,
    ["Plasmablade"] = 15,
    ["Slasher"] = 15,
    ["Vampire's Edge"] = 15,
    ["Deathshard"] = 13,
    ["Eternalcane"] = 13,
    ["Gingerblade"] = 13,
    ["Jinglegun"] = 13,
    ["Lugercane"] = 13,
    ["Minty"] = 13,
    ["Nebula"] = 13,
    ["Virtual"] = 13,
    ["Battleaxe"] = 12,
    ["Cookiecane"] = 12,
    ["Gingermint"] = 12,
    ["Swirly Blade"] = 12,
    ["Chill"] = 10,
    ["Clockwork"] = 10,
    ["Fang"] = 10,
    ["Frostsaber"] = 10,
    ["Heat"] = 10,
    ["Spider"] = 10,
    ["Tides"] = 10,
    ["Bioblade"] = 8,
    ["Eternal III"] = 8,
    ["Eternal IV"] = 8,
    ["Hallow's Blade"] = 8,
    ["Hallow's Edge"] = 8,
    ["Handsaw"] = 8,
    ["Boneblade"] = 7,
    ["Eternal"] = 7,
    ["Eternal II"] = 7,
    ["Frostbite"] = 7,
    ["Ghostblade"] = 7,
    ["Ice Dragon"] = 7,
    ["Ice Shard"] = 7,
    ["Prismatic"] = 7,
    ["Pumpking"] = 7,
    ["Saw"] = 7,
    ["Xmas"] = 7,
    ["Eggblade"] = 5,
    ["Flames"] = 5,
    ["Snowflake"] = 5,
    ["Winter's Edge"] = 5,
    ["Peppermint"] = 4,
    ["Cookieblade"] = 3,
    ["Blue Seer"] = 3,
    ["Purple Seer"] = 3,
    ["Red Seer"] = 3,
    ["Seer"] = 3,
    ["Orange Seer"] = 2,
    ["Yellow Seer"] = 2,
    ["Chroma Traveler's Gun"] = 135000,
    ["Chroma Evergun"] = 58000,
    ["Chroma Evergreen"] = 46000,
    ["Chroma Bauble"] = 33000,
    ["Chroma Constellation"] = 28500,
    ["Chroma Vampire's Gun"] = 22500,
    ["Chroma Alienbeam"] = 19500,
    ["Chroma Raygun"] = 12500,
    ["Chroma Sunrise"] = 8500,
    ["Chroma Snowcannon"] = 7750,
    ["Chroma Emberscythe"] = 6750,
    ["Chroma Blizzard"] = 5500,
    ["Chroma Sunset"] = 5500,
    ["Chroma Emberbow"] = 4750,
    ["Chroma Snowstorm"] = 4250,
    ["Chroma Heart Wand"] = 3500,
    ["Chroma Snow Dagger"] = 2350,
    ["Chroma Watergun"] = 2300,
    ["Chroma Ornament"] = 1850,
    ["Chroma Treat"] = 1775,
    ["Chroma Sweet"] = 1725,
    ["Chroma Embersickle"] = 1600,
    ["Chroma Icecream"] = 1450,
    ["Chroma Immortal"] = 1425,
    ["Chroma Mortal"] = 1425,
    ["Chroma Sands"] = 850,
    ["Chroma Beachy"] = 800,
    ["Chroma Darkbringer"] = 65,
    ["Chroma Lightbringer"] = 60,
    ["Chroma Luger"] = 50,
    ["Chroma Candleflame"] = 40,
    ["Chroma Laser"] = 40,
    ["Chroma Elderwood Blade"] = 37,
    ["Chroma Swirly Gun"] = 35,
    ["Chroma Deathshard"] = 33,
    ["Chroma Cookiecane"] = 32,
    ["Chroma Fang"] = 32,
    ["Chroma Gemstone"] = 32,
    ["Chroma Shark"] = 32,
    ["Chroma Slasher"] = 30,
    ["Chroma Heat"] = 28,
    ["Chroma Seer"] = 27,
    ["Chroma Tides"] = 27,
    ["Chroma Gingerblade"] = 25,
    ["Chroma Saw"] = 23,
    ["Chroma Boneblade"] = 22,
    ["Corrupt"] = 230,
}

local function stripText(value)
    value = tostring(value or "")
    value = value:gsub("<.->", "")
    value = value:gsub("[%c]", " ")
    value = value:gsub("%s+", " ")
    return value:gsub("^%s+", ""):gsub("%s+$", "")
end

local function normalize(value)
    value = stripText(value):lower()
    value = value:gsub("_", " ")
    value = value:gsub("%s+", " ")
    return value:gsub("^%s+", ""):gsub("%s+$", "")
end

local function compactName(value)
    return normalize(value):gsub("[^%w]", "")
end

local NORMALIZED_PRICES = {}
local COMPACT_PRICES = {}
for itemName, value in pairs(PRICES) do
    NORMALIZED_PRICES[normalize(itemName)] = value
    COMPACT_PRICES[compactName(itemName)] = value
end

local function isTextObject(object)
    return object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")
end

local function getText(object)
    if not isTextObject(object) then return "" end
    local ok, value = pcall(function() return object.Text end)
    return ok and stripText(value) or ""
end

local function isVisible(object)
    -- Only respect the Visible/Enabled state of the object and its ancestors.
    -- Do NOT reject items outside a ScrollingFrame's current viewport:
    -- their cards are still part of the active inventory and must contribute
    -- to the full-tab total while the player scrolls.
    local current = object
    while current do
        if current:IsA("GuiObject") and not current.Visible then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return true
end

local function hasArtwork(card)
    for _, child in ipairs(card:GetDescendants()) do
        if isVisible(child) then
            if child:IsA("ImageLabel") or child:IsA("ImageButton") then
                local ok, image = pcall(function() return child.Image end)
                if ok and type(image) == "string" and image ~= "" and image ~= "rbxassetid://0"
                    and not tostring(child.Name):lower():find("background", 1, true)
                    and not tostring(child.Name):lower():find("border", 1, true) then
                    return true
                end
            elseif child:IsA("ViewportFrame") then
                for _, rendered in ipairs(child:GetDescendants()) do
                    if rendered:IsA("BasePart") or rendered:IsA("Model") then return true end
                end
            end
        end
    end
    return false
end

local function hasChromaTag(card)
    local tags = card:FindFirstChild("Tags", true)
    if tags then
        if isTextObject(tags) and isVisible(tags) and normalize(getText(tags)) == "chroma" then
            return true
        end
        for _, child in ipairs(tags:GetDescendants()) do
            if isTextObject(child) and isVisible(child) and normalize(getText(child)) == "chroma" then
                return true
            end
        end
    end

    -- Some profile layouts put the Chroma badge outside the Tags frame.
    for _, child in ipairs(card:GetDescendants()) do
        if isTextObject(child) and isVisible(child) and normalize(getText(child)) == "chroma" then
            return true
        end
    end
    return false
end

local function resolveName(textObject, card)
    local name = getText(textObject)
    if name == "" or name:match("^[xX]%d+$") then return nil end
    if hasChromaTag(card) and not normalize(name):match("^chroma%s") then
        name = "Chroma " .. name
    end
    return name
end

local function colorDistance(a, b)
    local dr = a.R - b.R
    local dg = a.G - b.G
    local db = a.B - b.B
    return math.sqrt(dr * dr + dg * dg + db * db)
end

local function rarityFromColor(color)
    local bestRarity, bestDistance = nil, math.huge
    for rarity, target in pairs(RARITY_COLORS) do
        local distance = colorDistance(color, target)
        if distance < bestDistance then
            bestRarity, bestDistance = rarity, distance
        end
    end

    -- First use the known MM2 label-strip palette.
    if bestDistance <= 0.30 then
        return bestRarity
    end

    -- Fallback for slightly different UI shades / gradients.
    -- Green = Uncommon, cyan/blue = Rare, magenta = Godly,
    -- purple = Ancient, orange/red = Legendary.
    local hue, saturation, value = color:ToHSV()
    if value < 0.12 then return nil end
    if saturation < 0.18 then return "Common" end
    if hue >= 0.23 and hue <= 0.43 then return "Uncommon" end
    if hue > 0.43 and hue <= 0.62 then return "Rare" end
    if hue >= 0.78 and hue <= 0.96 then return "Godly" end
    if hue > 0.62 and hue < 0.78 then return "Ancient" end
    if hue >= 0.02 and hue < 0.16 then return "Legendary" end
    return nil
end

local function getRarityFromTitle(titleLabel, card)
    -- Prefer an explicit visible rarity marker if the UI provides one.
    for _, child in ipairs(card:GetDescendants()) do
        if child ~= titleLabel and isTextObject(child) and isVisible(child) then
            local text = normalize(getText(child))
            local lower = text:lower()
            if lower == "common" or lower == "uncommon" or lower == "rare"
                or lower == "legendary" or lower == "godly" or lower == "ancient"
                or lower == "unique" or lower == "vintage" then
                return text:sub(1, 1):upper() .. text:sub(2)
            end
        end
    end

    -- In MM2 the colored strip behind the weapon name indicates rarity.
    -- Inspect only the narrow name strip (never the dark card body).
    local current = titleLabel
    while current and current ~= card do
        if current:IsA("GuiObject") then
            local cardHeight = math.max(1, card.AbsoluteSize.Y)
            local cardWidth = math.max(1, card.AbsoluteSize.X)
            local size = current.AbsoluteSize
            local isNameStrip = size.Y <= cardHeight * 0.38
                and size.Y >= 6 and size.X >= cardWidth * 0.50
                and current.AbsolutePosition.Y >= card.AbsolutePosition.Y + cardHeight * 0.50

            if isNameStrip and current.BackgroundTransparency < 0.98 then
                local rarity = rarityFromColor(current.BackgroundColor3)
                if rarity then return rarity end

                -- MM2 rarity bands can be gradients. Match individual gradient
                -- stops (not only the averaged color) so cyan Uncommon is detected.
                for _, decoration in ipairs(current:GetChildren()) do
                    if decoration:IsA("UIGradient") then
                        local points = decoration.Color.Keypoints
                        local r, g, b = 0, 0, 0
                        for _, point in ipairs(points) do
                            rarity = rarityFromColor(point.Value)
                            if rarity then return rarity end
                            r = r + point.Value.R
                            g = g + point.Value.G
                            b = b + point.Value.B
                        end
                        if #points > 0 then
                            rarity = rarityFromColor(Color3.new(r / #points, g / #points, b / #points))
                            if rarity then return rarity end
                        end
                    end
                end
            end
        end
        current = current.Parent
    end
    return nil
end

local INCLUDED_RARITIES = {
    Godly = true,
    Chroma = true,
    Ancient = true,
    Unique = true,
    Vintage = true,
}

local function isIncludedInTotal(rarity)
    return rarity ~= nil and INCLUDED_RARITIES[rarity] == true
end

local function lookupPrice(name)
    if not name then return nil end
    return NORMALIZED_PRICES[normalize(name)] or COMPACT_PRICES[compactName(name)]
end

local function findCardForName(nameLabel, root)
    local current = nameLabel.Parent
    while current and current ~= root do
        if current:IsA("GuiObject") and isVisible(current) then
            local size = current.AbsoluteSize
            if size.X >= 45 and size.Y >= 55 and size.X <= 360 and size.Y <= 420 and hasArtwork(current) then
                return current
            end
        end
        current = current.Parent
    end
    return nil
end

local function getQuantity(card)
    for _, child in ipairs(card:GetDescendants()) do
        if isTextObject(child) and child.Name ~= CARD_LABEL_NAME then
            local count = getText(child):match("^[xX](%d+)$")
            if count then return math.max(1, tonumber(count) or 1) end
        end
    end
    return 1
end

local function getOrCreateLabel(parent, name, width, height)
    local label = parent:FindFirstChild(name)
    if label and not label:IsA("TextLabel") then
        label:Destroy()
        label = nil
    end
    if not label then
        label = Instance.new("TextLabel")
        label.Name = name
        label.BackgroundTransparency = 1
        label.BorderSizePixel = 0
        label.ZIndex = 100
        label.Parent = parent
    end
    label.Size = UDim2.fromOffset(width, height)
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
    label.ZIndex = 100
    label.Visible = true
    return label
end

local function styleCardValue(card, value)
    local label = getOrCreateLabel(card, CARD_LABEL_NAME, 48, 18)
    label.AnchorPoint = Vector2.new(0.5, 0)
    label.Position = UDim2.new(0.5, 0, 0, 2)
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 12
    label.TextColor3 = GOLD
    label.TextStrokeColor3 = Color3.fromRGB(25, 20, 12)
    label.TextStrokeTransparency = 0.12
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Text = value == nil and "?" or tostring(value)
end

local cachedProfileRoot = nil
local cachedProfileHeader = nil

local function findProfileRoot()
    -- Reuse the same profile UI while it remains mounted. Re-discover only
    -- when the profile is rebuilt or the old header is removed.
    if cachedProfileRoot and cachedProfileHeader
        and cachedProfileRoot.Parent
        and cachedProfileHeader.Parent
        and cachedProfileRoot:IsDescendantOf(playerGui)
        and cachedProfileHeader:IsDescendantOf(cachedProfileRoot) then
        return cachedProfileRoot, cachedProfileHeader
    end

    cachedProfileRoot = nil
    cachedProfileHeader = nil
    local header
    for _, object in ipairs(playerGui:GetDescendants()) do
        if isTextObject(object) and isVisible(object) then
            local text = getText(object)
            if text:lower():find("'s weapons", 1, true) or text:lower():find("’s weapons", 1, true) then
                header = object
                break
            end
        end
    end
    if not header then return nil end

    local current = header.Parent
    local fallback = nil
    while current and current ~= playerGui do
        if current:IsA("GuiObject") then
            local hasSeason, hasClassic, hasHoliday = false, false, false
            for _, child in ipairs(current:GetDescendants()) do
                if isTextObject(child) and isVisible(child) then
                    local text = normalize(getText(child))
                    if text == "season 1" then hasSeason = true end
                    if text == "classic" then hasClassic = true end
                    if text == "holiday" then hasHoliday = true end
                end
            end
            if hasSeason and hasClassic and hasHoliday then
                fallback = current
                break
            end
        end
        current = current.Parent
    end
    if fallback and header then
        cachedProfileRoot = fallback
        cachedProfileHeader = header
    end
    return fallback, header
end

local function findSectionHeadings(root)
    local headings = {}
    for _, object in ipairs(root:GetDescendants()) do
        if isTextObject(object) and isVisible(object) then
            local text = normalize(getText(object))
            if text:find("christmas", 1, true) then
                table.insert(headings, {kind = "Christmas", object = object, y = object.AbsolutePosition.Y})
            elseif text:find("halloween", 1, true) then
                table.insert(headings, {kind = "Halloween", object = object, y = object.AbsolutePosition.Y})
            end
        end
    end
    table.sort(headings, function(a, b) return a.y < b.y end)
    return headings
end

local function setHeaderTotal(root, header, total)
    if not header or not header.Parent then return end

    -- Nudge username's Weapons slightly right, only once per profile instance.
    if not header:GetAttribute("MM2_ProfileShifted") then
        header.Position = UDim2.new(header.Position.X.Scale, header.Position.X.Offset + 42,
            header.Position.Y.Scale, header.Position.Y.Offset)
        header:SetAttribute("MM2_ProfileShifted", true)
    end

    local parent = header.Parent
    local label = getOrCreateLabel(parent, HEADER_LABEL_NAME, 220, 30)
    local headerX = header.AbsolutePosition.X - parent.AbsolutePosition.X
    local headerY = header.AbsolutePosition.Y - parent.AbsolutePosition.Y
    label.AnchorPoint = Vector2.new(0, 0)
    -- Keep the value centered vertically in the top Weapons title strip and
    -- a little higher than the previous version, to avoid tab/card overlap.
    label.Position = UDim2.fromOffset(math.max(4, headerX - 245), math.max(0, headerY - 7))
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 21
    label.TextColor3 = WHITE
    label.TextStrokeTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Text = "Total value = " .. tostring(total)
end

local function setSectionTotal(root, heading, total)
    local object = heading.object
    if not object or not object.Parent then return end

    -- Keep the total in the SAME scrolling content parent as its event heading.
    -- The previous version parented it to the profile root and recalculated
    -- AbsolutePosition on a timer, which made the label lag/jump while scrolling.
    -- A shared parent makes the heading and total move together with zero polling lag.
    local labelParent = object.Parent
    if not labelParent or not labelParent:IsA("GuiObject") then return end
    local label = getOrCreateLabel(labelParent, SECTION_LABEL_NAME .. "_" .. heading.kind, 190, 30)

    local textWidth = object.TextBounds.X
    -- Convert once to the shared scrolling parent's coordinate space.
    -- Both heading and total then scroll together without timer-driven jumps.
    local headingX = object.AbsolutePosition.X - labelParent.AbsolutePosition.X
    local headingY = object.AbsolutePosition.Y - labelParent.AbsolutePosition.Y
    local textStartX = headingX
    if object.TextXAlignment == Enum.TextXAlignment.Center then
        textStartX = textStartX + math.max(0, (object.AbsoluteSize.X - textWidth) / 2)
    elseif object.TextXAlignment == Enum.TextXAlignment.Right then
        textStartX = textStartX + math.max(0, object.AbsoluteSize.X - textWidth)
    end

    -- Event name first, total value immediately to its right.
    local x = textStartX + textWidth + 14
    local y = headingY + (object.AbsoluteSize.Y - 30) / 2

    label.AnchorPoint = Vector2.new(0, 0)
    label.Position = UDim2.fromOffset(x, y)
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 21
    label.TextColor3 = WHITE
    label.TextStrokeTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Text = "Total value = " .. tostring(total)
end

local function findSectionOverlay(root, kind)
    if not root then return nil end
    local wanted = SECTION_LABEL_NAME .. "_" .. kind
    for _, descendant in ipairs(root:GetDescendants()) do
        if descendant.Name == wanted and descendant:IsA("GuiObject") then
            return descendant
        end
    end
    return nil
end

local function hideSectionTotals(root)
    for _, kind in ipairs({"Christmas", "Halloween"}) do
        local label = findSectionOverlay(root, kind)
        if label then label.Visible = false end
    end
end

local function hideAllOverlays()
    local root = cachedProfileRoot
    local header = cachedProfileHeader
    if header and header.Parent then
        local headerLabel = header.Parent:FindFirstChild(HEADER_LABEL_NAME)
        if headerLabel and headerLabel:IsA("GuiObject") then
            headerLabel.Visible = false
        end
    end
    if root and root.Parent then
        for _, kind in ipairs({"Christmas", "Halloween"}) do
            local label = findSectionOverlay(root, kind)
            if label then label.Visible = false end
        end
    end
end

local function updateProfile()
    local root, header = findProfileRoot()
    if not root or not isVisible(root) or not isVisible(header) then
        hideAllOverlays()
        return
    end

    local headings = findSectionHeadings(root)
    local cards = {}
    local seenCards = {}

    -- Read every active-tab title label, including cards outside the current
    -- ScrollingFrame viewport. The parent Visible state still excludes inactive
    -- tabs, while clipping is intentionally ignored for full-inventory totals.
    for _, object in ipairs(root:GetDescendants()) do
        if isTextObject(object) and object.Name ~= CARD_LABEL_NAME and isVisible(object) then
            local raw = getText(object)
            if raw ~= "" and not raw:match("^[xX]%d+$") then
                local card = findCardForName(object, root)
                local isTitleRegion = card and object.AbsolutePosition.Y >=
                    (card.AbsolutePosition.Y + card.AbsoluteSize.Y * 0.52)
                if card and isTitleRegion and not seenCards[card] then
                    local name = resolveName(object, card)
                    if name then
                        seenCards[card] = true
                        local rarity = hasChromaTag(card) and "Chroma" or getRarityFromTitle(object, card)
                        table.insert(cards, {
                            card = card,
                            name = name,
                            y = card.AbsolutePosition.Y,
                            value = lookupPrice(name),
                            quantity = getQuantity(card),
                            rarity = rarity,
                        })
                    end
                end
            end
        end
    end

    local overall = 0
    local sectionTotals = {Christmas = 0, Halloween = 0}
    for _, item in ipairs(cards) do
        -- Values remain visible on priced cards, but Common / Uncommon / Rare
        -- never contribute to totals. Unknown rarity is excluded safely.
        if item.value ~= nil then
            styleCardValue(item.card, item.value)
        else
            local oldLabel = item.card:FindFirstChild(CARD_LABEL_NAME)
            if oldLabel then oldLabel.Text = "?" end
        end

        if item.value ~= nil and isIncludedInTotal(item.rarity) then
            local subtotal = item.value * item.quantity
            overall = overall + subtotal

            local currentSection = nil
            for index, heading in ipairs(headings) do
                local nextHeading = headings[index + 1]
                if item.y >= heading.y and (not nextHeading or item.y < nextHeading.y) then
                    currentSection = heading.kind
                end
            end
            if currentSection and sectionTotals[currentSection] ~= nil then
                sectionTotals[currentSection] = sectionTotals[currentSection] + subtotal
            end
        end
    end

    setHeaderTotal(root, header, overall)

    -- The section overlays are parented to the profile root, so explicitly hide
    -- them when switching to Season 1 / Classic. This prevents stale Holiday text.
    local headingKinds = {}
    for _, heading in ipairs(headings) do headingKinds[heading.kind] = true end
    for _, kind in ipairs({"Christmas", "Halloween"}) do
        if not headingKinds[kind] then
            local stale = findSectionOverlay(root, kind)
            if stale then stale.Visible = false end
        end
    end
    for _, heading in ipairs(headings) do
        setSectionTotal(root, heading, sectionTotals[heading.kind] or 0)
    end
end

-- Remove only this script's old overlay objects if the script is re-executed.
for _, object in ipairs(playerGui:GetDescendants()) do
    if object.Name == CARD_LABEL_NAME or object.Name == HEADER_LABEL_NAME
        or object.Name == SECTION_LABEL_NAME .. "_Christmas"
        or object.Name == SECTION_LABEL_NAME .. "_Halloween" then
        object:Destroy()
    end
end

-- Initial pass, then low-frequency polling. The old Heartbeat callback woke
-- every rendered frame and performed a full recursive UI scan every 0.35 s.
-- This worker sleeps between scans and only updates while the profile is open.
pcall(updateProfile)

task.spawn(function()
    while playerGui.Parent do
        local ok, err = pcall(updateProfile)
        if not ok then
            warn("[MM2 Profile Value Viewer] Update error: " .. tostring(err))
        end
        task.wait(REFRESH_INTERVAL)
    end
end)

print("[MM2 Profile Value Viewer] Loaded. Low-frequency scanner enabled (1.5s).")


-- ================================================================
-- Trade Value Viewer (integrated; separate lightweight worker)
-- Uses the same 190-item price table and rarity rules as the profile.
-- Only reads the visible TradeGUI; no remotes or trade actions.
-- ================================================================
local TRADE_CARD_LABEL = "MM2_TradeValueLabel"
local TRADE_TOTAL_LABEL = "MM2_TradeTotalValue"
local TRADE_REFRESH_INTERVAL = 0.35
local cachedTradeGui = nil
local cachedTradeRoot = nil

local function tradeVisible(instance)
    if not instance then return false end
    local current = instance
    while current do
        if current:IsA("GuiObject") and not current.Visible then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return true
end

local function findTradeRoot()
    if cachedTradeRoot and cachedTradeRoot.Parent
        and cachedTradeRoot:IsDescendantOf(playerGui)
        and cachedTradeGui and cachedTradeGui.Parent then
        return cachedTradeGui, cachedTradeRoot
    end

    cachedTradeGui = playerGui:FindFirstChild("TradeGUI")
    if not cachedTradeGui then
        cachedTradeRoot = nil
        return nil, nil
    end

    local container = cachedTradeGui:FindFirstChild("Container")
    cachedTradeRoot = container and container:FindFirstChild("Trade") or nil
    return cachedTradeGui, cachedTradeRoot
end

local function tradeCardName(slot)
    if not slot or not slot:IsA("GuiObject") then return nil, nil end
    local preferred, fallback = nil, nil
    local chroma = hasChromaTag(slot)
    for _, object in ipairs(slot:GetDescendants()) do
        if isTextObject(object) and tradeVisible(object) then
            local raw = getText(object)
            local key = normalize(raw)
            if raw ~= "" and key ~= "chroma" and not key:match("^[xX]%s*%d+$") then
                local candidate = chroma and ("Chroma " .. raw) or raw
                local known = lookupPrice(candidate) ~= nil or lookupPrice(raw) ~= nil
                if known then
                    if object.Name == "ItemName" or object.Name == "Title" or object.Name == "Name" then
                        preferred = {object, raw}
                    elseif not fallback then
                        fallback = {object, raw}
                    end
                end
            end
        end
    end

    local found = preferred or fallback
    if not found then return nil, nil end
    local itemName = found[2]
    if chroma and not normalize(itemName):match("^chroma%s") then
        itemName = "Chroma " .. itemName
    end
    return found[1], itemName
end

local function tradeQuantity(slot)
    local quantity = 1
    for _, object in ipairs(slot:GetDescendants()) do
        if isTextObject(object) and object.Name ~= TRADE_CARD_LABEL then
            local count = getText(object):match("^[xX]%s*(%d+)$")
            if count then quantity = math.max(quantity, tonumber(count) or 1) end
        end
    end
    return quantity
end

local function getTradeCardLabel(slot)
    local label = slot:FindFirstChild(TRADE_CARD_LABEL)
    if label and not label:IsA("TextLabel") then
        label:Destroy()
        label = nil
    end
    if not label then
        label = Instance.new("TextLabel")
        label.Name = TRADE_CARD_LABEL
        label.BackgroundTransparency = 1
        label.BorderSizePixel = 0
        label.AnchorPoint = Vector2.new(0.5, 0)
        label.Position = UDim2.new(0.5, 0, 0, 3)
        label.Size = UDim2.fromOffset(54, 18)
        label.Font = Enum.Font.GothamBlack
        label.TextSize = 12
        label.TextColor3 = GOLD
        label.TextStrokeColor3 = Color3.fromRGB(25, 20, 12)
        label.TextStrokeTransparency = 0.12
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.ZIndex = 100
        label.Parent = slot
    end
    return label
end

local function findTradeOfferHeading(tradeRoot, offer, container)
    local expected = offer.Name == "YourOffer" and "youroffer" or "theiroffer"
    local best, bestDistance = nil, math.huge
    local targetY = container.AbsolutePosition.Y

    -- The game's heading is not always parented inside YourOffer/TheirOffer.
    -- Search the whole trade panel, but exclude item slots and choose the
    -- matching heading immediately above this offer's item grid.
    for _, object in ipairs(tradeRoot:GetDescendants()) do
        if isTextObject(object) then
            local key = compactName(getText(object))
            if key == expected and not object:IsDescendantOf(container) then
                local distance = math.abs(targetY - object.AbsolutePosition.Y)
                if distance < bestDistance then
                    best = object
                    bestDistance = distance
                end
            end
        end
    end
    return best
end

local function getTradeTotalLabel(tradeRoot, offer, container)
    local sideName = offer.Name == "YourOffer" and "YourOffer" or "TheirOffer"
    local uniqueName = TRADE_TOTAL_LABEL .. "_" .. sideName

    -- Remove labels from older builds that were accidentally left inside
    -- the offer grid/first item slot. Keep only our fixed panel-level label.
    for _, object in ipairs(tradeRoot:GetDescendants()) do
        if object:IsA("TextLabel") and object.Name == TRADE_TOTAL_LABEL
            and object.Name ~= uniqueName then
            object:Destroy()
        end
    end

    local heading = findTradeOfferHeading(tradeRoot, offer, container)
    local label = tradeRoot:FindFirstChild(uniqueName)
    if label and not label:IsA("TextLabel") then
        label:Destroy()
        label = nil
    end
    if not label then
        label = Instance.new("TextLabel")
        label.Name = uniqueName
        label.Parent = tradeRoot
    end

    -- Anchor the total in the fixed header row, not in Container/NewItem1.
    -- If the original YOUR OFFER/THEIR OFFER label exists, use its exact
    -- screen position and hide it; otherwise place the total just above grid.
    local rootPosition = tradeRoot.AbsolutePosition
    local x, y
    if heading then
        x = heading.AbsolutePosition.X - rootPosition.X
        y = heading.AbsolutePosition.Y - rootPosition.Y
        heading.Visible = false
    else
        x = container.AbsolutePosition.X - rootPosition.X
        y = container.AbsolutePosition.Y - rootPosition.Y - 32
    end

    label.AnchorPoint = Vector2.new(0, 0)
    label.Position = UDim2.fromOffset(x, y)
    label.Size = UDim2.fromOffset(math.max(330, container.AbsoluteSize.X), 28)
    label.Visible = true
    label.BackgroundTransparency = 1
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 19
    label.TextColor3 = WHITE
    label.TextStrokeColor3 = Color3.fromRGB(20, 20, 20)
    label.TextStrokeTransparency = 0.25
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextWrapped = false
    label.TextScaled = false
    label.ZIndex = 150
    return label
end

local function updateTradeOffer(tradeRoot, offer)
    if not offer or not offer:IsA("GuiObject") then return end
    local container = offer:FindFirstChild("Container")
    if not container or not container:IsA("GuiObject") then return end

    local total, includedParts, hasUnknown = 0, {}, false
    for index = 1, 4 do
        local slot = container:FindFirstChild("NewItem" .. index)
        if slot and slot:IsA("GuiObject") then
            local nameLabel, itemName = tradeCardName(slot)
            local valueLabel = slot:FindFirstChild(TRADE_CARD_LABEL)
            if nameLabel and itemName then
                valueLabel = getTradeCardLabel(slot)
                local value = lookupPrice(itemName)
                valueLabel.Text = value ~= nil and tostring(value) or "?"

                local rarity
                if hasChromaTag(slot) then
                    rarity = "Chroma"
                else
                    rarity = getRarityFromTitle(nameLabel, slot)
                end
                if isIncludedInTotal(rarity) then
                    if value ~= nil then
                        local quantity = tradeQuantity(slot)
                        total = total + value * quantity
                        includedParts[#includedParts + 1] = tostring(value)
                            .. (quantity > 1 and ("x" .. quantity) or "")
                    else
                        includedParts[#includedParts + 1] = "?"
                        hasUnknown = true
                    end
                end
            elseif valueLabel then
                valueLabel:Destroy()
            end
        end
    end

    local totalLabel = getTradeTotalLabel(tradeRoot, offer, container)

    local text
    if #includedParts == 0 then
        text = "Total value = 0"
    elseif hasUnknown then
        text = table.concat(includedParts, " + ") .. " = ?"
    else
        text = table.concat(includedParts, " + ") .. " = " .. tostring(total)
    end
    if totalLabel.Text ~= text then totalLabel.Text = text end
end

local function updateTrade()
    local gui, tradeRoot = findTradeRoot()
    if not gui or not tradeRoot or not tradeVisible(gui) or not tradeVisible(tradeRoot) then
        return false
    end
    local yourOffer = tradeRoot:FindFirstChild("YourOffer")
    local theirOffer = tradeRoot:FindFirstChild("TheirOffer")
    if yourOffer then updateTradeOffer(tradeRoot, yourOffer) end
    if theirOffer then updateTradeOffer(tradeRoot, theirOffer) end
    return true
end

task.spawn(function()
    while playerGui.Parent do
        local ok, err = pcall(updateTrade)
        if not ok then
            warn("[MM2 Trade Value Viewer] Update error: " .. tostring(err))
        end
        task.wait(TRADE_REFRESH_INTERVAL)
    end
end)

print("[MM2 Trade Value Viewer] Integrated and enabled.")
