-- Configs de arma compartilhadas entre cliente e servidor.
-- O servidor é a fonte da verdade pra dano/alcance/cadência — o cliente NUNCA
-- envia esses números, só o id da arma. Assim não dá pra forjar dano.

export type Recoil = {
	Vertical: number, -- graus de kick pra cima por tiro
	Horizontal: number, -- variação lateral aleatória (graus)
}

export type WeaponConfig = {
	Name: string,
	Damage: number,
	HeadMultiplier: number,
	FireRate: number, -- segundos entre tiros
	MagSize: number,
	ReserveAmmo: number,
	ReloadTime: number,
	Automatic: boolean,
	Range: number, -- studs
	Recoil: Recoil,
	Animations: { [string]: string }, -- nome -> rbxassetid
}

local Weapons: { [string]: WeaponConfig } = {
	AK47 = {
		Name = "AK47",
		Damage = 35,
		HeadMultiplier = 2,
		FireRate = 0.1,
		MagSize = 30,
		ReserveAmmo = 90,
		ReloadTime = 2.4,
		Automatic = true,
		Range = 500,
		Recoil = {
			Vertical = 1.1,
			Horizontal = 0.45,
		},
		Animations = {
			-- Publique cada anim no Studio e cole o id aqui. Idle precisa ser Looped.
			Idle = "rbxassetid://0",
			Fire = "rbxassetid://112208517863417",
			Reload = "rbxassetid://91644225486642",
		},
	},
}

return Weapons
