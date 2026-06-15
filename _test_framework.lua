-- Test framework (busted-compatible subset)
local _tests = {}
local _current_describe = nil

function describe(name, fn)
  local prev = _current_describe
  _current_describe = (_current_describe and _current_describe .. ' > ' or '') .. name
  fn()
  _current_describe = prev
end

function it(name, fn)
  _tests[#_tests + 1] = {name = (_current_describe and _current_describe .. ' > ' or '') .. name, fn = fn}
end

-- Custom assert with busted-style methods
local _orig_assert = assert
local custom_assert = setmetatable({}, {
  __call = function(_, v, msg) return _orig_assert(v, msg) end,
  __index = function(_, k)
    if k == 'equal' then return function(a, b)
      if a ~= b then error(string.format('expected [%s] == [%s]', tostring(a), tostring(b)), 2) end
    end
    elseif k == 'is_true' then return function(v)
      if v ~= true then error(string.format('expected true, got %s', tostring(v)), 2) end
    end
    elseif k == 'is_false' then return function(v)
      if v ~= false then error(string.format('expected false, got %s', tostring(v)), 2) end
    end
    elseif k == 'is_nil' then return function(v)
      if v ~= nil then error(string.format('expected nil, got %s', tostring(v)), 2) end
    end
    elseif k == 'is_not_nil' then return function(v)
      if v == nil then error('expected non-nil', 2) end
    end
    elseif k == 'error' then return function(fn)
      local ok = pcall(fn)
      if ok then error('expected an error', 2) end
    end
    elseif k == 'has_error' then return function(fn)
      local ok = pcall(fn)
      if ok then error('expected an error', 2) end
    end
    else return nil
    end
  end
})

_G.assert = custom_assert

return _tests
