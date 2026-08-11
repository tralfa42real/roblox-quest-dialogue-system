local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type RateLimiter = {
	Check: (self: RateLimiter, key: string | number) -> boolean,
	Reset: (self: RateLimiter, key: string | number) -> (),
}

function RateLimiter.new(limit: number, windowSeconds: number): RateLimiter
	assert(limit > 0, "limit must be greater than zero")
	assert(windowSeconds > 0, "windowSeconds must be greater than zero")

	return setmetatable({
		_limit = limit,
		_windowSeconds = windowSeconds,
		_buckets = {},
	}, RateLimiter) :: any
end

function RateLimiter:Check(key: string | number): boolean
	local now = os.clock()
	local bucket = self._buckets[key]

	if bucket == nil or now - bucket.StartedAt >= self._windowSeconds then
		self._buckets[key] = {
			StartedAt = now,
			Count = 1,
		}
		return true
	end

	if bucket.Count >= self._limit then
		return false
	end

	bucket.Count += 1
	return true
end

function RateLimiter:Reset(key: string | number)
	self._buckets[key] = nil
end

return RateLimiter

