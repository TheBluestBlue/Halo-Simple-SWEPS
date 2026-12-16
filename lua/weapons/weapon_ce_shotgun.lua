if SERVER then AddCSLuaFile("shared.lua") end
include("shared.lua")

function SWEP:QueuePump(delay)
	if not SERVER then return end

	local wep = self
	timer.Simple(delay, function()
		if not IsValid(wep) or not IsValid(wep.Owner) then return end
		if wep.Owner:GetActiveWeapon() ~= wep then return end
		if wep:GetReloading() then return end
		wep:SendWeaponAnim(ACT_SHOTGUN_PUMP)
		wep:EmitSound("weapons/m90_pump.wav", 75, 100, 1, CHAN_STATIC)
	end)
end

game.AddAmmoType({
	name = "M90Ammo",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = 0.375,
	npcdmg = 0.375,
	force = 100,
	maxcarry = 120,
	minsplash = 10,
	maxsplash = 5
})

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
end


function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	if self:GetReloading() then
		if self:Clip1() <= 0 then return end
		if SERVER then self:SetReloading(false) end
	end

	self:FireBullets({
		Attacker = self.Owner,
		Inflictor = self,
		Num = 15,
		Src = self.Owner:GetShootPos(),
		Dir = self.Owner:GetAimVector(),
		Spread = Vector(0.20, 0.20, 0),
		Tracer = 1,
		Force = 10,
		Damage = 9.2,
		AmmoType = self.Primary.Ammo
	})

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

	local vm = self.Owner:GetViewModel()
	if IsFirstTimePredicted() then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			vm:SetPlaybackRate(0.6)
		end
	end
	self:QueuePump(0.50)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/m90_fire.wav", 75, 100, 1, CHAN_STATIC)

	self:TakePrimaryAmmo(1)
	self:SetNextPrimaryFire(CurTime() + 1.2)
end

if CLIENT then
	language.Add("M90Ammo_ammo", "M90 Ammo")
end


function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Reloading")
	self:NetworkVar("Float", 0, "ReloadTime")
end

function SWEP:Reload()
	if not SERVER then return end
	if self:GetReloading() then return end
	if self:Clip1() >= self.Primary.ClipSize then return end
	if self.Owner:GetAmmoCount(self.Primary.Ammo) <= 0 then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self.WasEmpty = self:Clip1() <= 0

	self:SetReloading(true)
	self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_START)
	self.Owner:SetAnimation(PLAYER_RELOAD)
	self:SetReloadTime(CurTime() + self.ReloadStartTime)
	self:SetNextPrimaryFire(CurTime() + self.ReloadStartTime)
end

function SWEP:Think()
	if not SERVER or not self:GetReloading() then return end
	if CurTime() < self:GetReloadTime() then return end

	local owner = self.Owner
	if not IsValid(owner) then self:SetReloading(false) return end

	if self:Clip1() < self.Primary.ClipSize and owner:GetAmmoCount(self.Primary.Ammo) > 0 then
		self:SendWeaponAnim(ACT_VM_RELOAD)
		owner:EmitSound("weapons/m90_reload" .. math.random(1, 6) .. ".wav", 75, 100, 1, CHAN_ITEM)
		self:SetClip1(self:Clip1() + 1)
		owner:RemoveAmmo(1, self.Primary.Ammo)
		self:SetReloadTime(CurTime() + self.ReloadInsertTime)
	else
		self:SetReloading(false)

		if self.WasEmpty then
			self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH)
			self:QueuePump(0.40)
			self:SetNextPrimaryFire(CurTime() + 0.40 + 0.4)
		else
			self:SendWeaponAnim(ACT_VM_IDLE)
			self:SetNextPrimaryFire(CurTime() + 0.2)
		end

		self.WasEmpty = false
	end
end

SWEP.Spawnable = true
SWEP.PrintName = "HCE Shotgun"
SWEP.Category = "Halo Simple SWEPS"
SWEP.Author = "BlauBoxx"
SWEP.HoldType = "shotgun"
SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_shotgun.mdl"
SWEP.WorldModel = "models/weapons/w_shotgun.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false
SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize = 12
SWEP.Primary.DefaultClip = 36
SWEP.Primary.Ammo = "M90Ammo"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.ReloadStartTime  = 0.5
SWEP.ReloadInsertTime = 0.4
SWEP.ReloadFinishTime = 0.5
SWEP.Slot = 3
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/shotgun/shotgun.mdl", bone = "ValveBiped.Gun", rel = "", pos = Vector(0, 4, -15), angle = Angle(90, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/shotgun/shotgun.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(5.031, 1, -0.5), angle = Angle(-4.528, 0, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

