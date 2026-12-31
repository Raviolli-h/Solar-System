local Targeting = {}

function Targeting.inRange(weapon, scale, distance, height, dot)
	local reach = weapon.range + (scale - 1) * 3
	if distance > reach or math.abs(height) >= 10 then
		return false
	end
	if distance <= 6 then
		return true
	end
	local cone = weapon.style == "shoot" and math.min(weapon.cone, 0.75) or math.min(weapon.cone, -0.15)
	return dot >= cone
end

function Targeting.zombieTarget(candidates, reach)
	local nearest, victim
	for _, candidate in ipairs(candidates) do
		if not nearest or candidate.distance < nearest.distance
			or (candidate.distance == nearest.distance and nearest.protected and not candidate.protected)
		then
			nearest = candidate
		end
		if not candidate.protected and candidate.distance <= 1 and candidate.range <= reach
			and (not victim or candidate.range < victim.range)
		then
			victim = candidate
		end
	end
	return victim or nearest
end

return Targeting
