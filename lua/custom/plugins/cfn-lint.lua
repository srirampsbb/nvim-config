vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'

-- Only treat YAML buffers that look like CloudFormation templates as CFN.
local function is_cfn_template(bufnr)
  if vim.bo[bufnr].filetype ~= 'yaml' then return false end
  local text = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), '\n')
  return text:find('AWSTemplateFormatVersion', 1, true) ~= nil or text:find('Type:%s*[\'"]?AWS::') ~= nil
end

local group = vim.api.nvim_create_augroup('cfn-lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = group,
  callback = function(args)
    if vim.bo[args.buf].modifiable and is_cfn_template(args.buf) then lint.try_lint('cfn_lint', { ignore_errors = true }) end
  end,
})
