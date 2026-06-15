-- Test runner: loads framework, spec files, and runs tests
package.loaded['luacov'] = {}

local _tests = dofile('_test_framework.lua')

-- Load spec files
dofile('spec/object_spec.lua')
dofile('spec/chaining_spec.lua')
dofile('spec/table_spec.lua')

-- Run collected tests
local passed, failed, errors = 0, 0, {}
for _, t in ipairs(_tests) do
  local ok, err = pcall(t.fn)
  if ok then
    passed = passed + 1
    io.write('.')
  else
    failed = failed + 1
    io.write('F')
    errors[#errors + 1] = {name = t.name, err = tostring(err)}
  end
end
io.write('\n\n')
for _, e in ipairs(errors) do
  print('FAIL: ' .. e.name)
  print('  ' .. e.err)
end
print(string.format('\n%d passed, %d failed, %d total', passed, failed, passed + failed))
if failed > 0 then os.exit(1) end
