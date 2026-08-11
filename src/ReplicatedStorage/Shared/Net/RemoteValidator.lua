local RemoteValidator = {}

export type Schema = {
	[string]: string,
}

function RemoteValidator.Validate(payload: any, schema: Schema): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end

	for field, expectedType in pairs(schema) do
		if type(payload[field]) ~= expectedType then
			return false, `{field} must be {expectedType}`
		end
	end

	return true, nil
end

return RemoteValidator

