local ls = require 'luasnip'
local f = ls.function_node
local fmt = require('luasnip.extras.fmt').fmt

return {
  ls.snippet(
    'spdx',
    fmt(
      [[
SPDX-FileCopyrightText: {} Jiandong Qiu
SPDX-License-Identifier: Apache-2.0
]],
      {
        f(function() return os.date '%Y' end),
      }
    )
  ),
}
