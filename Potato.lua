-- POTATO CLAY MODE - ALL STAR OPTIMIZATION
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local Lighting = game:GetService("Lighting")

-- 1. เปลี่ยนทุกอย่างเป็นวัสดุ Plastic เรียบๆ (ดินน้ำมัน)
for _, v in pairs(workspace:GetDescendants()) do
    if v:IsA("Part") or v:IsA("MeshPart") or v:IsA("UnionOperation") then
        v.Material = Enum.Material.Plastic
        v.Reflectance = 0
        -- ลบ Texture ถ้ามี
        if v:FindFirstChildWhichIsA("Texture") then v:FindFirstChildWhichIsA("Texture"):Destroy() end
        if v:FindFirstChildWhichIsA("Decal") then v:FindFirstChildWhichIsA("Decal"):Destroy() end
    end
end

-- 2. เคลียร์ Lighting ให้โล่งที่สุด
Lighting.GlobalShadows = false
Lighting.Brightness = 2
Lighting.FogEnd = 9e9
Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)

-- 3. ลบเสียงและสิ่งที่ไม่จำเป็น
for _, sound in pairs(workspace:GetDescendants()) do
    if sound:IsA("Sound") then
        sound:Stop()
        sound:Destroy()
    end
end

-- 4. ตั้งค่า Terrain ให้เป็นแบบโล่งๆ
if Terrain then
    Terrain.WaterWaveSize = 0
    Terrain.WaterReflectance = 0
end

-- 5. ปิด Post-Processing (เอฟเฟกต์หน้าจอ)
for _, effect in pairs(Lighting:GetChildren()) do
    if effect:IsA("PostEffect") then
        effect.Enabled = false
    end
end

print("Potato Clay Mode Activated! Enjoy the FPS!")
