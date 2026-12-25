-- HIVE STARTUP
-- Installed on both Queen computer and turtles.
-- The same launcher selects the correct program automatically.

if turtle then
    shell.run("drone.lua")
else
    shell.run("queen.lua")
end
