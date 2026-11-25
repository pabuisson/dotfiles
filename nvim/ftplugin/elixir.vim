iabbr <buffer> iop IO.puts
iabbr <buffer> ioi IO.inspect
iabbr <buffer> iop-- IO.puts(String.duplicate("-", 50))<ESC>
iabbr <buffer> adg alias Digiforma.

" Fold All Tests
nnoremap <leader>fat :g/\<test\> ".*do/norm $zf%<CR>

" Fold alias/import/require blocks when opening the file
lua << EOF
local directive = vim.regex([[^\s*\(alias\|import\|require\)\>]])

local function fold_module_directives()
  if vim.wo.foldmethod ~= "manual" then
    return
  end

  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local last = #lines
  local lnum = 1
  while lnum <= last do
    if not directive:match_str(lines[lnum]) then
      lnum = lnum + 1
    else
      local start = lnum
      while lnum <= last and directive:match_str(lines[lnum]) do
        -- Multi-line directive, e.g. `alias Foo.{` ... `}`
        if lines[lnum]:find("{[^}]*$") then
          while lnum < last and not lines[lnum]:find("}", 1, true) do
            lnum = lnum + 1
          end
        end
        lnum = lnum + 1
      end

      if lnum - 1 > start then
        vim.cmd(("%d,%dfold"):format(start, lnum - 1))
      end
    end
  end
end

local group = vim.api.nvim_create_augroup("ElixirFoldDirectives", { clear = false })
local bufnr = vim.api.nvim_get_current_buf()
vim.api.nvim_clear_autocmds({ group = group, buffer = bufnr })
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = group,
  buffer = bufnr,
  callback = function(args)
    -- Folds are window-local: fold once per (window, buffer) pair
    local key = "elixir_directives_folded_" .. args.buf
    if not vim.w[key] then
      fold_module_directives()
      vim.w[key] = true
    end
  end,
})
EOF

" Projectionist
autocmd User ProjectionistDetect call projectionist#append(getcwd(),
      \ {
      \   "lib/*.ex": {
      \     "type":      "src",
      \     "alternate": "test/lib/{}_test.exs",
      \     "template": [
      \       "# lib/{}.ex",
      \       "defmodule XXX do",
      \       "end"
      \     ]
      \   },
      \   "test/*_test.exs": {
      \     "type":      "test",
      \     "alternate": "{}.ex",
      \     "template": [
      \       "# test/{}_test.exs",
      \       "defmodule XXX do",
      \       " ",
      \       "  use ExUnit.Case",
      \       " ",
      \       "  alias XXX",
      \       " ",
      \       "  describe \"#myfunc/1\" do",
      \       "    test \"description\" do",
      \       "      assert true",
      \       "    end",
      \       "  end",
      \       " ",
      \       "end"
      \     ]
      \   }
      \ })


" ===================================
" === Toggle @tag :focus in tests ===
" ===================================
function! ToggleTestFocus()
  " Save the current cursor position
  let l:save_cursor = getpos(".")

  " Search backward for the test line
  let l:test_line = search('^\s*test\s\+', 'bcnW')

  " If test line found
  if l:test_line > 0
    " Check if the previous line has @tag :focus
    let l:prev_line = l:test_line - 1
    let l:prev_line_content = getline(l:prev_line)

    if l:prev_line_content =~ '^\s*@tag\s\+:focus\s*$'
      " Remove the @tag :focus line
      execute l:prev_line . "delete"
    else
      " Add @tag :focus before the test line
      let l:indent = matchstr(getline(l:test_line), '^\s*')
      call append(l:test_line - 1, l:indent . "@tag :focus")
    endif
  endif

  " Restore cursor position
  call setpos('.', l:save_cursor)
endfunction

:command! ToggleTestFocus :call ToggleTestFocus()
nnoremap <leader>tt :call ToggleTestFocus()<CR>
