if SERVER then AddCSLuaFile("shared.lua") end
include("shared.lua")

if CLIENT then
	function SWEP:AdjustMouseSensitivity()
		local level = self:GetNWInt("M6DZoom", 0)
		if level > 0 then
			return self.ZoomLevels[level] / 90
		end
	end
end

game.AddAmmoType({
	name = "SRS99DAmmo",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = 0.375,
	npcdmg = 0.375,
	force = 100,
	maxcarry = 120,
	minsplash = 10,
	maxsplash = 5
})

SWEP.ZoomLevels = {30, 15}

function SWEP:Holster()
	if self.Unscope then self:Unscope() end

	if CLIENT and IsValid(self.Owner) then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end

	return true
end

function SWEP:Deploy()
	if self.Unscope then self:Unscope() end
	return true
end

function SWEP:Reload()
	if self:DefaultReload(ACT_VM_RELOAD) then
		self:Unscope()
		if IsFirstTimePredicted() then
			self:EmitSound("weapons/smg1/smg1_reload.wav")
		end
	end
end

function SWEP:SetZoomLevel(level)
	if not SERVER or not IsValid(self.Owner) then return end

	self:SetNWInt("M6DZoom", level)
	self:SetNWBool("M6DScoped", level > 0)

	local fov = level > 0 and self.ZoomLevels[level] or 0
	self.Owner:SetFOV(fov, 0.15)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)

	if SERVER then
		local level = self:GetNWInt("M6DZoom", 0) + 1
		if level > #self.ZoomLevels then level = 0 end
		self:SetZoomLevel(level)
	end

	if IsFirstTimePredicted() then
		self:EmitSound("weapons/m6d_zoom.wav", 75, 100, 1, CHAN_STATIC)
	end
end

function SWEP:Unscope()
	if SERVER and IsValid(self.Owner) then
		self:SetNWBool("M6DScoped", false)
		self:SetZoomLevel(0)
		self.Owner:SetFOV(0, 0.15)
	end
end

if CLIENT then
	function SWEP:AdjustMouseSensitivity()
		if self:GetNWBool("M6DScoped", false) then
			return 0.4
		end
	end
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end
	
	local level = self:GetNWInt("M6DZoom", 0)
	local cone = level == 0 and 0.015 or 0.0001 / level

	self:FireBullets({
		Attacker = self.Owner,
		Inflictor = self,
		Num = 1,
		Src = self.Owner:GetShootPos(),
		Dir = self.Owner:GetAimVector(),
		Spread = Vector(cone, cone, 0),
		Tracer = 1,
		Force = 30,
		Damage = 62,
		AmmoType = self.Primary.Ammo
	})

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/sr_fire.wav", 90, 100, 1, CHAN_STATIC)

	self:TakePrimaryAmmo(1)
	self:SetNextPrimaryFire(CurTime() + 0.8)
end

if CLIENT then
	language.Add("SRS99DAmmo_ammo", "SRS99D-S2 AM Ammo")
end

SWEP.Spawnable = true
SWEP.HoldType = "crossbow"
SWEP.PrintName = "H3 Sniper Rifle"
SWEP.Category = "Halo Simple SWEPS"
SWEP.Author = "BlauBoxx"
SWEP.ViewModelFOV = 56
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.Primary.ClipSize = 4
SWEP.Primary.DefaultClip = 16
SWEP.Primary.Ammo = "SRS99DAmmo"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Slot = 3
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/valk/h3/unsc/weapons/sniperrifle/sniperrifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-5, 0.9, -1), angle = Angle(6.792, -6.792, -180), size = Vector(1.1, 1.1, 1.1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/valk/h3/unsc/weapons/sniperrifle/sniperrifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4.5, 1, 0.5), angle = Angle(-9.057, 0, -180), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

