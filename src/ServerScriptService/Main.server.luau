--!strict
-- Point d'entrée serveur : tous les Init, puis tous les Start.

local services = {}
for _, module in script.Parent.Services:GetChildren() do
	if module:IsA("ModuleScript") then
		table.insert(services, (require :: any)(module))
	end
end
for _, service in services do
	if service.Init then
		service:Init()
	end
end
for _, service in services do
	if service.Start then
		task.spawn(service.Start, service)
	end
end
