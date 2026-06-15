-- Minimal test runner (busted-compatible subset)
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

local assert = setmetatable({}, {__index = function(_, k)
  if k == 'equal' then return function(a, b)
    if a ~= b then error(string.format('expected %s == %s', tostring(a), tostring(b)), 2) end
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
  else return _G.assert[k]
  end
end})
_G.assert = assert

-- Run tests
local passed, failed, errors = 0, 0, {}
for _, t in ipairs(_tests) do
  local ok, err = pcall(t.fn)
  if ok then
    passed = passed + 1
    io.write('.')
  else
    failed = failed + 1
    io.write('F')
    errors[#errors + 1] = {name = t.name, err = err}
  end
end
io.write('\n\n')
for _, e in ipairs(errors) do
  print('FAIL: ' .. e.name)
  print('  ' .. tostring(e.err))
end
print(string.format('\n%d passed, %d failed, %d total', passed, failed, passed + failed))
if failed > 0 then os.exit(1) end
