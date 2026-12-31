--!strict
-- Point d'entrée client : démarre chaque contrôleur.

for _, module in script.Parent:WaitForChild("Controllers"):GetChildren() do
	if module:IsA("ModuleScript") then
		task.spawn(function()
			(require :: any)(module):Start()
		end)
	end
end
