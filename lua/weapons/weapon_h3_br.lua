if SERVER then AddCSLuaFile("shared.lua") end
include("shared.lua")

game.AddAmmoType({
	name = "BR55HBSRAmmo",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = 0.375,
	npcdmg = 0.375,
	force = 100,
	maxcarry = 120,
	minsplash = 10,
	maxsplash = 5
})

SWEP.Primary.Automatic = false
SWEP.BurstCount = 3
SWEP.BurstDelay = 0.07
SWEP.BurstCooldown = 0.1

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "BurstLeft")
	self:NetworkVar("Float", 0, "NextBurstShot")
end

function SWEP:Holster()
    self:SetBurstLeft(0)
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
	self:SetBurstLeft(0)
	if self.Unscope then self:Unscope() end
	return true
end

function SWEP:ShootOnce()
	if self:Clip1() <= 0 then
		self:SetBurstLeft(0)
		return
	end
	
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
		Damage = 5.6,
		AmmoType = self.Primary.Ammo
	})

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/br_fire" .. math.random(1,7) .. ".wav", 90, 100, 1, CHAN_STATIC)
	self:TakePrimaryAmmo(1)
end

function SWEP:Reload()
	if self:DefaultReload(ACT_VM_RELOAD) then
		self:SetBurstLeft(0)
		self:Unscope()
		if IsFirstTimePredicted() then
			self:EmitSound("weapons/smg1/smg1_reload.wav")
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
	if self:GetBurstLeft() > 0 then return end

	self:ShootOnce()
	self:SetBurstLeft(self.BurstCount - 1)
	self:SetNextBurstShot(CurTime() + self.BurstDelay)
	self:SetNextPrimaryFire(CurTime() + self.BurstDelay * self.BurstCount + self.BurstCooldown)
end

function SWEP:Think()
	if not SERVER then return end
	if self:GetBurstLeft() <= 0 then return end
	if CurTime() < self:GetNextBurstShot() then return end

	self:ShootOnce()
	self:SetBurstLeft(self:GetBurstLeft() - 1)
	self:SetNextBurstShot(CurTime() + self.BurstDelay)
end

if CLIENT then
	language.Add("BR55HBSRAmmo_ammo", "BR55HB SR Ammo")
end

SWEP.Spawnable = true
SWEP.PrintName = "H3 Battle Rifle"
SWEP.Category = "Halo Simple SWEPS"
SWEP.Author = "BlauBoxx"
SWEP.HoldType = "ar2"
SWEP.Primary.ClipSize = 36
SWEP.Primary.DefaultClip = 108
SWEP.Primary.Ammo = "BR55HBSRAmmo"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Slot = 2
SWEP.ViewModelFOV = 45
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}
SWEP.SCKMaterials = {}
SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/valk/h3/unsc/weapons/battlerifle/battlerifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-2, 1.2, 0.5), angle = Angle(6.792, -6.792, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/valk/h3/unsc/weapons/battlerifle/battlerifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4, 1, 1), angle = Angle(-11.321, 0, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

