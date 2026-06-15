-- Standalone validation harness for partition/overlapping/aperture/pairwise.
-- Run with: lua spec/_partition_smoke.lua   (busted is broken in this sandbox)
package.path = "./?.lua;" .. package.path
local M = require "moses"

local failures, total = 0, 0

local function collect(iter)
  local out = {}
  for p in iter do out[#out+1] = p end
  return out
end

local function fmt(t)
  if type(t) ~= "table" then return tostring(t) end
  local parts = {}
  for _, v in ipairs(t) do
    parts[#parts+1] = type(v) == "table" and ("{"..fmt(v).."}") or tostring(v)
  end
  return table.concat(parts, ",")
end

local function check(name, got, expected)
  total = total + 1
  if M.isEqual(got, expected) then
    print("ok   - " .. name)
  else
    failures = failures + 1
    print("FAIL - " .. name)
    print("        expected: " .. fmt(expected))
    print("        got:      " .. fmt(got))
  end
end

-- Asserts that building AND fully consuming the iterator never raises.
local function checkSafe(name, factory)
  total = total + 1
  local ok, err = pcall(function() return collect(factory()) end)
  if ok then
    print("ok   - " .. name .. " (no error)")
  else
    failures = failures + 1
    print("FAIL - " .. name .. " raised: " .. tostring(err))
  end
end

local function checkEmpty(name, factory)
  total = total + 1
  local ok, res = pcall(function() return collect(factory()) end)
  if ok and #res == 0 then
    print("ok   - " .. name .. " (empty, no error)")
  else
    failures = failures + 1
    if not ok then
      print("FAIL - " .. name .. " raised: " .. tostring(res))
    else
      print("FAIL - " .. name .. " expected empty, got: " .. fmt(res))
    end
  end
end

local r = M.range

-- ===== Regression: existing documented behavior must be unchanged =====
check("partition(1..10,5)", collect(M.partition(r(1,10),5)), {r(1,5), r(6,10)})
check("partition(1..10,3)", collect(M.partition(r(1,10),3)), {r(1,3), r(4,6), r(7,9), {10}})
check("partition(1..10,4,pad=0)", collect(M.partition(r(1,10),4,0)), {{1,2,3,4},{5,6,7,8},{9,10,0,0}})

check("overlapping(1..10,2)", collect(M.overlapping(r(1,10),2)),
  {{1,2},{2,3},{3,4},{4,5},{5,6},{6,7},{7,8},{8,9},{9,10}})
check("overlapping(1..10,3)", collect(M.overlapping(r(1,10),3)),
  {{1,2,3},{3,4,5},{5,6,7},{7,8,9},{9,10}})
check("overlapping(1..10,5)", collect(M.overlapping(r(1,10),5)),
  {{1,2,3,4,5},{5,6,7,8,9},{9,10}})
check("overlapping(1..10,3,pad=0)", collect(M.overlapping(r(1,10),3,0)),
  {{1,2,3},{3,4,5},{5,6,7},{7,8,9},{9,10,0}})
check("overlapping(1..10,5,pad=0)", collect(M.overlapping(r(1,10),5,0)),
  {{1,2,3,4,5},{5,6,7,8,9},{9,10,0,0,0}})

check("aperture(1..5,2)", collect(M.aperture(r(1,5),2)), {{1,2},{2,3},{3,4},{4,5}})
check("aperture(1..5,3)", collect(M.aperture(r(1,5),3)), {{1,2,3},{2,3,4},{3,4,5}})
check("aperture(1..5,4)", collect(M.aperture(r(1,5),4)), {{1,2,3,4},{2,3,4,5}})
check("aperture(1..5,5)", collect(M.aperture(r(1,5),5)), {{1,2,3,4,5}})
check("pairwise(1..5)", collect(M.pairwise(r(1,5))), {{1,2},{2,3},{3,4},{4,5}})

-- ===== Requirement 1: omitting n uses the documented default =====
check("partition(1..4) default n=1", collect(M.partition(r(1,4))), {{1},{2},{3},{4}})
check("overlapping(1..5) default n=2", collect(M.overlapping(r(1,5))),
  {{1,2},{2,3},{3,4},{4,5}})
check("aperture(1..5) default n=2", collect(M.aperture(r(1,5))),
  {{1,2},{2,3},{3,4},{4,5}})

-- ===== Requirement 2: illegal sizes are unified -> empty, never crash =====
for _, bad in ipairs({0, -1, -5}) do
  checkEmpty("partition(1..5,"..bad..")",   function() return M.partition(r(1,5), bad) end)
  checkEmpty("overlapping(1..5,"..bad..")", function() return M.overlapping(r(1,5), bad) end)
  checkEmpty("aperture(1..5,"..bad..")",    function() return M.aperture(r(1,5), bad) end)
end
-- n=1 is below overlapping/aperture minimum (would otherwise step by 0)
checkEmpty("overlapping(1..5,1)", function() return M.overlapping(r(1,5), 1) end)
checkEmpty("aperture(1..5,1)",    function() return M.aperture(r(1,5), 1) end)
-- non-number sizes must also degrade to empty rather than erroring on compare
checkEmpty("partition(1..5,'x')", function() return M.partition(r(1,5), "x") end)
checkEmpty("overlapping(1..5,{})", function() return M.overlapping(r(1,5), {}) end)

-- ===== Requirement 3 & 6: empty array across all four =====
checkEmpty("partition({})",   function() return M.partition({}, 2) end)
checkEmpty("overlapping({})", function() return M.overlapping({}, 2) end)
checkEmpty("aperture({})",    function() return M.aperture({}, 2) end)
checkEmpty("pairwise({})",    function() return M.pairwise({}) end)
checkEmpty("partition({}) default n", function() return M.partition({}) end)

-- ===== Requirement 6: single-element arrays =====
check("partition({1},2)", collect(M.partition({1},2)), {{1}})
check("partition({1},2,pad=0)", collect(M.partition({1},2,0)), {{1,0}})
check("partition({1}) default", collect(M.partition({1})), {{1}})
checkEmpty("overlapping({1},2)", function() return M.overlapping({1},2) end)
checkEmpty("aperture({1},2)",    function() return M.aperture({1},2) end)
checkEmpty("pairwise({1})",      function() return M.pairwise({1}) end)

-- ===== Requirement 4: padding still correct at boundaries =====
check("partition({1,2,3},2,pad=0)", collect(M.partition({1,2,3},2,0)), {{1,2},{3,0}})
check("partition({1,2,3,4,5},2,pad=9)", collect(M.partition({1,2,3,4,5},2,9)),
  {{1,2},{3,4},{5,9}})
check("overlapping({1,2,3,4},3,pad=0)", collect(M.overlapping({1,2,3,4},3,0)),
  {{1,2,3},{3,4,0}})
-- exact-fit: last partition full, no padding added
check("partition(1..4,2,pad=0) exact fit", collect(M.partition(r(1,4),2,0)), {{1,2},{3,4}})

print(string.format("\n%d/%d checks passed, %d failed", total - failures, total, failures))
os.exit(failures == 0 and 0 or 1)
