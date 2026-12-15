if SERVER then AddCSLuaFile("shared.lua") end
include("shared.lua")

game.AddAmmoType({
	name = "M6DAmmo",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = 0.375,
	npcdmg = 0.375,
	force = 100,
	maxcarry = 120,
	minsplash = 10,
	maxsplash = 5
})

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
			self:EmitSound("weapons/pistol/pistol_reload1.wav")
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)

	local scoped = not self:GetNWBool("M6DScoped", false)

	if SERVER then
		self:SetNWBool("M6DScoped", scoped)
		self.Owner:SetFOV(scoped and 30 or 0, 0.15)
	end

	if IsFirstTimePredicted() then
		self:EmitSound("weapons/m6d_zoom.wav")
	end
end

function SWEP:Unscope()
	if SERVER and IsValid(self.Owner) then
		self:SetNWBool("M6DScoped", false)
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
	
	local cone = self:GetNWBool("M6DScoped", false) and 0.008 or 0.015

	self:FireBullets({
		Attacker = self.Owner,
		Inflictor = self,
		Num = 1,
		Src = self.Owner:GetShootPos(),
		Dir = self.Owner:GetAimVector(),
		Spread = Vector(cone, cone, 0),
		Tracer = 1,
		Force = 10,
		Damage = 18.8,
		AmmoType = self.Primary.Ammo
	})

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/m6d_fire.wav", 90, 100, 1, CHAN_STATIC)

	self:TakePrimaryAmmo(1)
	self:SetNextPrimaryFire(CurTime() + 0.21)
end

if CLIENT then
	language.Add("M6DAmmo_ammo", "M6D Ammo")
end

SWEP.Spawnable = true
SWEP.PrintName = "HCE Pistol"
SWEP.Category = "Halo Simple SWEPS"
SWEP.Author = "BlauBoxx"
SWEP.HoldType = "pistol"
SWEP.Primary.ClipSize = 12
SWEP.Primary.DefaultClip = 60
SWEP.Primary.Ammo = "M6DAmmo"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Slot = 1
SWEP.ViewModelFOV = 50
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}
SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/magnum/magnum.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4, 1.3, 0), angle = Angle(4, 0, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/magnum/magnum.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.2, 1.2, 0.4), angle = Angle(0, 0, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
