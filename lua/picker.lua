return setmetatable({}, {
  __index = function(_, name)
    return function(...)
      return require('telescope.builtin')[name](...)
    end
  end,
})
