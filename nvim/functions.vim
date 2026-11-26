" ======================================
" ===   Delete trailing whitespace   ===
" === and weird mac alt+space spaces ===
" ======================================

" On Mac OS, typing alt+space insert a non-regular space character that's not visible but
" can generate random errors. Let's replace them with regular spaces on save
function! ReplaceNonUnicodeWhitespaces()
  if exists('b:noAutoWhitespaceFix')
    return
  endif
  "1. Save last search, and cursor position.
  let _s=@/
  let l = line(".")
  let c = col(".")
  "2. Do the business:
  %s/\%o240/ /e
  "3. Clean up: restore search history and cursor position
  let @/=_s
  call cursor(l, c)
endfunction

augroup customfunctions
  autocmd!
  " autocmd BufWrite * :call StripTrailingWhitespaces()
  autocmd BufWrite * :call ReplaceNonUnicodeWhitespaces()
  autocmd FileType yaml let b:noAutoWhitespaceFix=1
  autocmd FileType po let b:noAutoWhitespaceFix=1
augroup END


" ===============================================
" === Open URIs with default Mac OS behaviour ===
" ===============================================
" FIXME: Doesn't work for md links because of parentheses
"        -> Should be fixed

function! HandleURI()
  let s:uri = matchstr( getline("."), "[a-z]*:\/\/[^ >,;:'\)]*" )
  echo s:uri
  if s:uri != ""
    exec "!open \"" . s:uri . "\""
  else
    echo "No URI found in line."
  endif
endfunction

nnoremap <Leader>w :call HandleURI()<CR>


" ==============================================
" === Count occurrences of word under cursor ===
" ==============================================

function! CountOccurrences()
  " 1. Retrieve cursor position
  let l = line('.')
  let c = col('.')
  " 2. count occurrences
  let word = expand('<cword>')
  execute '%s/'.word.'//gn'
  " 3. Restore cursor position
  call cursor(l, c)
endfunction

nnoremap <Leader>co :call CountOccurrences()<CR>


" ===================
" === Format JSON ===
" ===================

" TODO: replace "nil" with "null" and "=>" with ":" before calling python
com! FormatJSON %!python -m json.tool


" ========================================
" === Show current path in a YAML file ===
" ========================================
" https://vi.stackexchange.com/a/13519/7021

function! YAMLTree()
  let l:list = []
  let l:cur = getcurpos()[1]
  " Retrieve the current line indentation
  let l:indent = indent(l:cur) + 1
  " Loop from the cursor position to the top of the file
  for l:n in reverse(range(1, l:cur))
      let l:i = indent(l:n)
      let l:line = getline(l:n)
      let l:key = substitute(l:line, '^\s*\(\<\w\+\>\):.*', "\\1", '')
      " If the indentation decreased and the pattern matched
      if (l:i < l:indent && l:key !=# l:line)
          let l:list = add(l:list, l:key)
          let l:indent = l:i
      endif
  endfor
  let l:list = reverse(l:list)
  let @+ = join(l:list, '.')
  echo join(l:list, '.')
endfunction

nnoremap <leader>yml :call YAMLTree()<CR>

" ========================================
" === Show current path in a XML file ===
" ========================================

function! XMLTree()
  let l:list = []
  let l:cur = getcurpos()[1]
  let l:indent = indent(l:cur)

  " Loop from the cursor position to the top of the file
  for l:n in reverse(range(1, l:cur))
    let l:line = getline(l:n)
    let l:i = indent(l:n)

    " Match opening tags: <tagname> or <tagname attr="value">
    " Ignore self-closing tags: <tagname />
    " Ignore closing tags: </tagname>
    if l:line =~# '^\s*<[^/?!]' && l:line !~# '/>\s*$'
      " Extract tag name
      let l:tag = substitute(l:line, '^\s*<\([a-zA-Z0-9_:-]\+\).*', '\1', '')

      " If we found a valid tag and indentation is less than current
      if l:tag !=# l:line && l:i < l:indent
        let l:list = add(l:list, l:tag)
        let l:indent = l:i
      endif
    endif
  endfor

  let l:list = reverse(l:list)
  let @+ = join(l:list, '/')
  echo join(l:list, '/')
endfunction

nnoremap <leader>xml :call XMLTree()<CR>


" ==============================
" === Yank current file path ===
" ==============================
" Path relative to the git repo root (works for untracked files too),
" falls back to the path relative to cwd outside of a git repo
function! s:RepoRelativePath()
  let l:file = resolve(expand('%:p'))
  let l:root = systemlist('git -C '.shellescape(expand('%:p:h')).' rev-parse --show-toplevel')
  if v:shell_error || empty(l:root)
    return expand('%:.')
  endif
  let l:root = resolve(l:root[0]).'/'
  return l:file[len(l:root):]
endfunction

function! YankPath(mode)
  if a:mode == 'absolute'
    let @+ = expand("%:p")
  elseif a:mode == 'absolute_line'
    let @+ = expand("%:p").":".line(".")
  elseif a:mode == 'repo'
    let @+ = s:RepoRelativePath()
  elseif a:mode == 'repo_line'
    let @+ = s:RepoRelativePath().":".line(".")
  endif
  echo "Yanked: ".@+
endfunction

nnoremap <leader>yap :call YankPath('absolute')<CR>
nnoremap <leader>yal :call YankPath('absolute_line')<CR>
nnoremap <leader>yp :call YankPath('repo')<CR>
nnoremap <leader>yl :call YankPath('repo_line')<CR>



" ========================================
" ===  Remove item from quickfix list  ===
" ========================================
" When using `dd` in the quickfix list, remove the item from the quickfix list.
function! RemoveQFItem()
  let curqfidx = line('.') - 1
  let qfall = getqflist()
  call remove(qfall, curqfidx)
  call setqflist(qfall, 'r')
  execute curqfidx + 1 . "cfirst"
  :copen
endfunction

:command! RemoveQFItem :call RemoveQFItem()
autocmd FileType qf map <buffer> dd :RemoveQFItem<cr>


lua << EOF
-- -----------------------------------------
-- A few function to complement vim.pack,
-- especially regarding inactive plugins
-- and plugin deletion.
-- -----------------------------------------

function GetInactivePackages()
  return vim.iter(vim.pack.get())
    :filter(function(p) return not p.active end)
    :totable()
end

function ListInactivePacks()
  local inactive = GetInactivePackages()

  if #inactive == 0 then
    print("No inactive plugin.")
  else
    print("Inactive plugins (" .. #inactive .. ") :")
    for _, pack in ipairs(inactive) do
      print("- " .. pack.spec.name)
    end
  end
end

function CleanInactivePacks()
  local inactive = GetInactivePackages()

  if #inactive == 0 then
    vim.notify("No inactive plugin.")
    return
  end

  -- Show list of plugins to delete
  local msg = "Inactive plugins (" .. #inactive .. ") :\n"
  for _, pack in ipairs(inactive) do
    msg = msg .. "- " .. pack.spec.name .. " (" .. pack.path .. ")\n"
  end
  vim.notify(msg)

  -- Confirm
  local response = vim.fn.input("Delete these " .. #inactive .. " plugin(s) ? (y/N): ")
  if response:lower() ~= 'y' then
    vim.notify("Cancelled.")
    return
  end

  -- Supprimer les plugins
  local deleted = 0
  for _, pack in ipairs(inactive) do
    local ok, err = pcall(vim.pack.del, {pack.spec.name})
    if ok then
      -- vim.pack.del prints a success message on deletion
      deleted = deleted + 1
    else
      vim.notify("✗ Error when deleting " .. pack.spec.name .. ": " .. tostring(err))
    end
  end

  vim.notify(deleted .. " plugin(s) deleted")
end

vim.keymap.set('n', '<leader>pi', ListInactivePacks)
vim.keymap.set('n', '<leader>pc', CleanInactivePacks)
vim.keymap.set('n', '<leader>pu', vim.pack.update)

EOF
