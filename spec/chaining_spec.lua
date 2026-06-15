require 'luacov'
local M = require 'moses'

describe('Chaining specs', function()

   describe('chain', function()
  
    it('Chains a value',function()
      local v = M.chain({1,2,3,4})
        :filter(function(k) return k%2~=0 end)
        :max()
        :value()
      assert.equal(v, 3)
    end)
    
    it('M(value) is the same as M.chain(value)', function()
      local v = M({1,2,3,4})
        :filter(function(k) return k%2~=0 end)
        :max()
        :value()
      assert.equal(v, 3)    
    end)
    
  end) 
  
   describe('value', function()

    it('Unwraps a chained object',function()
      local t = {1,2,3}
      assert.equal(M.chain(t):value(), t)
      assert.equal(M(t):value(), t)
    end)

  end)

   describe('path in chain', function()

    it('reads nested values via chain', function()
      local obj = {a = {b = {c = 42}}}
      local v = M.chain(obj):path('a.b.c'):value()
      assert.equal(v, 42)
    end)

    it('reads nested values via varargs in chain', function()
      local obj = {a = {b = {c = 42}}}
      local v = M.chain(obj):path('a', 'b', 'c'):value()
      assert.equal(v, 42)
    end)

    it('returns nil for missing paths in chain', function()
      local obj = {a = {b = 1}}
      local v = M.chain(obj):path('x.y'):value()
      assert.is_nil(v)
    end)

  end)

   describe('hasPath in chain', function()

    it('checks path existence via chain', function()
      local obj = {a = {b = 1}}
      local v = M.chain(obj):hasPath('a.b'):value()
      assert.is_true(v)
    end)

    it('returns false for missing paths in chain', function()
      local obj = {a = {b = 1}}
      local v = M.chain(obj):hasPath('x.y'):value()
      assert.is_false(v)
    end)

  end)

   describe('setPath in chain', function()

    it('sets nested values via chain', function()
      local obj = {a = {b = 1}}
      local result = M.chain(obj):setPath({'a', 'b'}, 42):value()
      assert.equal(result.a.b, 42)
      assert.equal(obj.a.b, 1)
    end)

    it('creates intermediate tables via chain', function()
      local obj = {}
      local result = M.chain(obj):setPath({'x', 'y'}, 10):value()
      assert.equal(result.x.y, 10)
    end)

  end)   

end)