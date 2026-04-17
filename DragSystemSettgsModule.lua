local Settings = {}

Settings.MaxDistance = 20
Settings.Highlight = true

Settings.PCSettings = {
	RotationKey = Enum.KeyCode.R,
	ChangeRotationAxis = Enum.KeyCode.T,

	RotationKeyLabel = "R",
	ChangeRotationAxisLabel = "T",
}

Settings.GamePad = {
	RotationKey = Enum.KeyCode.ButtonR2,
	ChangeRotationAxis = Enum.KeyCode.ButtonR1,
	Grab = Enum.KeyCode.ButtonL1,

	RotationKeyLabel = "R2",
	ChangeRotationAxisLabel = "R1",
}

return Settings
