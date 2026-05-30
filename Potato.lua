-- ULTRA POTATO MODE (CLAY 100x)
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- 1. ฆ่าทุกอย่างที่ไม่ใช่ Part (ลบพวก Effect, Billboard, Attachment ทิ้งหมด)
for _, v in pairs(Workspace:GetDescendants()) do
    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("BillboardGui") then
        v:Destroy()
    end
end

-- 2. ลบทุกอย่างที่เป็น Mesh (ตัวละคร All Star จะกลายเป็นบล็อกเรียบๆ ไม่มีหัวไม่มีชุด)
for _, v in pairs(Workspace:GetDescendants()) do
    if v:IsA("MeshPart") then
        v.MeshId = "" -- ลบรูปทรงทิ้ง ให้เหลือแค่กล่อง
        v.Material = Enum.Material.Plastic
    end
end

-- 3. ลบเงามืดและแสงสะท้อนให้เหลือแค่สีตายตัว (Flat Color)
Lighting.GlobalShadows = false
Lighting.Brightness = 0
Lighting.Ambient = Color3.fromRGB(200, 200, 200)
Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)

-- 4. ตั้งค่าให้ FPS พุ่งกระฉูดด้วยการลดคุณภาพ Rendering แบบสุดโต่ง
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

print("Ultra Potato Mode: Clay Level 100x Activated!")
