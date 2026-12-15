if SERVER then AddCSLuaFile("shared.lua") end
include("shared.lua")

game.AddAmmoType({
	name = "MA5BAmmo",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE_AND_WHIZ,
	plydmg = 0.375,
	npcdmg = 0.375,
	force = 100,
	maxcarry = 120,
	minsplash = 10,
	maxsplash = 5
})

function SWEP:Reload()
	if self:DefaultReload(ACT_VM_RELOAD) then
		if IsFirstTimePredicted() then
			self:EmitSound("weapons/smg1/smg1_reload.wav")
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
end


function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	self:FireBullets({
		Attacker = self.Owner,
		Inflictor = self,
		Num = 1,
		Src = self.Owner:GetShootPos(),
		Dir = self.Owner:GetAimVector(),
		Spread = Vector(0.12, 0.12, 0),
		Tracer = 1,
		Force = 10,
		Damage = 5.8,
		AmmoType = self.Primary.Ammo
	})

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/arfire" .. math.random(1,4) .. ".wav", 90, 100, 1, CHAN_STATIC)

	self:TakePrimaryAmmo(1)
	self:SetNextPrimaryFire(CurTime() + 0.06)
end

if CLIENT then
	language.Add("MA5BAmmo_ammo", "MA5B Ammo")
end

SWEP.Spawnable = true
SWEP.PrintName = "HCE Assault Rifle"
SWEP.Category = "Halo Simple SWEPS"
SWEP.Author = "BlauBoxx"
SWEP.HoldType = "ar2"
SWEP.ViewModelFOV = 40
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.Primary.Automatic = true
SWEP.Primary.ClipSize = 60
SWEP.Primary.DefaultClip = 240
SWEP.Primary.Ammo = "MA5BAmmo"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Slot = 2
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}
SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/assaultrifle/assaultrifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3, 1.8, 1.5), angle = Angle(6.792, -6.792, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
 
SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/valk/ce/unsc/weapons/assaultrifle/assaultrifle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4, 1, 0.6), angle = Angle(-14.321, 0, -180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}
